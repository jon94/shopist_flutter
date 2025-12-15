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
import '../feature_operations.dart';
import '../main.dart';
import 'checkout_screen.dart';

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

  double totalAmount = 0.0;
  bool performingPurchase = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateCart();
  }

  @override
  void didPush() {
    super.didPush();
    _updateCart();
  }

  Future<void> _updateCart() async {
    cart = Provider.of<Cart>(context);

    final api = Provider.of<ShopistApi>(context, listen: false);

    globalLogger?.info('Cart is shown with ${cart?.items.length} items');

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

  void _checkoutTapped() {
    DatadogSdk.instance.rum
        ?.startFeatureOperation(FeatureOperationNames.displayCheckout);
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const CheckoutScreen()));
  }

  @override
  Widget build(BuildContext context) {
    var items = cart?.items ?? <CartRow>[];
    final theme = Theme.of(context);
    return items.isNotEmpty
        ? Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.only(
                    // Allow scrolling over the FAB
                    bottom: kFloatingActionButtonMargin + 64,
                  ),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    var row = items[index];
                    return CartProductRow(
                      row: row,
                      onQuantityChanged: (newQuantity) =>
                          _onProductCountChanged(row.product, newQuantity),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Subtotal: ${cart?.formatedSubtotal ?? '€0.00'}',
                        style: theme.textTheme.titleLarge!
                            .copyWith(fontWeight: FontWeight.bold)),
                    GestureDetector(
                      onTap: _checkoutTapped,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                            color: Colors.black,
                            borderRadius: BorderRadius.all(Radius.circular(8))),
                        child: Center(
                          child: Text(
                            'Checkout',
                            style: theme.textTheme.bodyLarge!
                                .copyWith(color: Colors.white),
                          ),
                        ),
                      ),
                    )
                  ],
                ),
              ),
            ],
          )
        : const Center(
            child: Text('Your cart is empty'),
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
