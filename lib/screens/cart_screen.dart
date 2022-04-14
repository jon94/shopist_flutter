// Unless explicitly stated otherwise all files in this repository are licensed under the Apache License Version 2.0.
// This product includes software developed at Datadog (https://www.datadoghq.com/).
// Copyright 2019-2022 Datadog, Inc.

import 'dart:async';
import 'dart:math';

import 'package:datadog_flutter_plugin/datadog_flutter_plugin.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../api/models.dart';
import '../api/shopist_api.dart';
import '../cart.dart';
import '../main.dart';

final currencyFormatter = NumberFormat.currency(symbol: '€');

final _cartRandom = Random();
void randomException() {
  crashRandomly();
  if (_cartRandom.nextInt(40) == 0) {
    throw ShopistApiException();
  }
}

class CartScreen extends StatefulWidget {
  const CartScreen({Key? key}) : super(key: key);

  @override
  _CartScreenState createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen>
    with RouteAware, DatadogRouteAwareMixin {
  Cart? cart;
  Future<void>? _updateCartFuture;
  ChargeBreakdown? _breakdown;
  DateTime? _pushTime;

  double totalAmount = 0.0;
  bool performingPurchase = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateCartFuture = _updateCart();
  }

  @override
  void didPush() {
    super.didPush();
    _pushTime = DateTime.now();
  }

  Future<void> _updateCart() async {
    cart = Provider.of<Cart>(context);

    final api = Provider.of<ShopistApi>(context, listen: false);

    _breakdown = await cart?.generateBreakdown(api);

    DatadogSdk.instance.logs
        ?.info('Cart is shown with ${cart?.items.length} items');

    unawaited(api.fakeUpdateInfoCall());
    unawaited(api.fakeFetchFontCall());
  }

  void _onProductCountChanged(Product product, int count) async {
    // Ignore when purchasing
    if (performingPurchase) return;

    if (cart == null || count <= 0) {
      var result = await _showRemovalDialog();
      if (result != null && result) {
        cart!.remove(product);
      }
    } else {
      cart!.changeQuantity(product, count);
    }
  }

  Future<bool?> _showRemovalDialog() {
    return showDialog<bool>(
      context: context,
      builder: (context) {
        void popWithResult(bool result) {
          Navigator.of(context).pop(result);
        }

        return AlertDialog(
          title: const Text('Remove Item?'),
          content:
              const Text('Do you want to remove this item from your cart?'),
          actions: [
            TextButton(
              onPressed: () => popWithResult(false),
              child: const Text('No'),
            ),
            TextButton(
              onPressed: () => popWithResult(true),
              child: const Text('Yes'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showSimpleAlert(String title, String text) {
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(text),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Ok'),
          ),
        ],
      ),
    );
  }

  Future<void> _performPurchase() async {
    DatadogSdk.instance.rum
        ?.addUserAction(RumUserActionType.tap, 'checkout tapped');
    if (cart?.items.isNotEmpty ?? false) {
      DatadogSdk.instance.rum?.addAttribute('hasPurchased', true);
      if (_pushTime != null) {
        final duration = DateTime.now().difference(_pushTime!);
        final time = duration.inMilliseconds / 1000;
        DatadogSdk.instance.logs
            ?.info('Pay tapped in ${time.toStringAsFixed(2)} seconds');
      }

      setState(() {
        performingPurchase = true;
      });

      final api = Provider.of<ShopistApi>(context, listen: false);
      final payment = Payment(checkout: Checkout.random());

      try {
        randomException();
        await api.checkout(payment, null);
        DatadogSdk.instance.rum?.addUserAction(RumUserActionType.custom,
            'Purchase', {'purchaseAmount': totalAmount});
        await _showSimpleAlert('Nice!', 'Your order has been placed!');
        cart?.clear();
        Navigator.of(context).pop();
      } on ShopistApiException {
        DatadogSdk.instance.rum
            ?.addUserAction(RumUserActionType.custom, 'Purchase failed');
        await _showSimpleAlert(
            'Uh oh..', 'Sorry, there was an error processing your request.');
      } finally {
        if (mounted) {
          setState(() {
            performingPurchase = false;
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    var items = cart?.items ?? <CartRow>[];
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.all(20),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Cart'),
              leading: const CloseButton(),
            ),
            floatingActionButton: FutureBuilder(
                future: _updateCartFuture,
                builder: (context, snapshot) {
                  return snapshot.connectionState == ConnectionState.done
                      ? FloatingActionButton(
                          child: performingPurchase
                              ? const CircularProgressIndicator(
                                  color: Colors.white)
                              : const Icon(Icons.credit_card),
                          onPressed: _performPurchase,
                        )
                      : Container();
                }),
            body: ListView.builder(
              padding: const EdgeInsets.only(
                // Allow scrolling over the FAB
                bottom: kFloatingActionButtonMargin + 64,
              ),
              itemCount: items.length + 1,
              itemBuilder: (context, index) {
                if (index < items.length) {
                  var row = items[index];
                  return CartProductRow(
                    row: row,
                    onQuantityChanged: (newQuantity) =>
                        _onProductCountChanged(row.product, newQuantity),
                  );
                } else {
                  return FutureBuilder(
                    future: _updateCartFuture,
                    builder: (context, snapshot) {
                      return Stack(
                        children: [
                          if (snapshot.connectionState ==
                                  ConnectionState.done &&
                              _breakdown != null)
                            ChargeBreakdownWidget(
                              chargeBreakdown: _breakdown!,
                            ),
                          if (snapshot.connectionState != ConnectionState.done)
                            const Center(
                              child: CircularProgressIndicator(),
                            )
                        ],
                      );
                    },
                  );
                }
              },
            ),
          ),
        ),
      ),
    );
  }
}

class CartProductRow extends StatelessWidget {
  final CartRow row;
  final QuantityChangeCallback onQuantityChanged;

  const CartProductRow({
    Key? key,
    required this.row,
    required this.onQuantityChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      child: SizedBox(
        height: 100,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: Image.network(
                row.product.cover,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(
              width: 12,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          row.product.name,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text('(${row.product.formattedPrice})'),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      QuantityWidget(
                        quantity: row.count,
                        onNewQuantity: onQuantityChanged,
                      ),
                      Expanded(
                        child: Text(
                          currencyFormatter.format(row.totalPrice),
                          textAlign: TextAlign.right,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}

typedef QuantityChangeCallback = void Function(int newQuantity);

class QuantityWidget extends StatelessWidget {
  static const double buttonSize = 50;

  final int quantity;
  final QuantityChangeCallback onNewQuantity;

  const QuantityWidget({
    Key? key,
    required this.quantity,
    required this.onNewQuantity,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(border: Border.all()),
      child: Row(
        children: [
          SizedBox.square(
            dimension: buttonSize,
            child: TextButton(
              onPressed: () => onNewQuantity(quantity - 1),
              child: const Text('-'),
            ),
          ),
          Text(
            quantity.toString(),
            textAlign: TextAlign.center,
          ),
          SizedBox.square(
            dimension: buttonSize,
            child: TextButton(
              onPressed: () => onNewQuantity(quantity + 1),
              child: const Text('+'),
            ),
          )
        ],
      ),
    );
  }
}

class ChargeBreakdownWidget extends StatelessWidget {
  final ChargeBreakdown chargeBreakdown;

  const ChargeBreakdownWidget({Key? key, required this.chargeBreakdown})
      : super(key: key);

  Widget chargeRow(String name, double? amount) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
      child: Row(
        children: [
          Expanded(
            child: Text(name),
          ),
          Text(currencyFormatter.format(amount ?? 0.0)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        chargeRow('Order Value', chargeBreakdown.orderValue),
        chargeRow('Tax', chargeBreakdown.tax),
        chargeRow('Shipping', chargeBreakdown.shipping),
        chargeRow('Discount', chargeBreakdown.discount),
        Container(
          padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Total',
                  style: theme.textTheme.headline5,
                ),
              ),
              Text(
                currencyFormatter.format(chargeBreakdown.total),
                style: theme.textTheme.headline5,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
