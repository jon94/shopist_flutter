// Unless explicitly stated otherwise all files in this repository are licensed under the Apache License Version 2.0.
// This product includes software developed at Datadog (https://www.datadoghq.com/).
// Copyright 2025-Present Datadog, Inc.
import 'package:datadog_flutter_plugin/datadog_flutter_plugin.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../api/models.dart';
import '../api/shopist_api.dart';
import '../cart.dart';
import '../feature_operations.dart';
import '../main.dart';
import 'cart_screen.dart';

final currencyFormatter = NumberFormat.currency(symbol: '€');

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen>
    with RouteAware, DatadogRouteAwareMixin {
  final TextEditingController _controller = TextEditingController();
  ChargeBreakdown? breakdown;
  Future<void>? _checkoutFuture;
  final Key _buttonKey = UniqueKey();
  DateTime? _pushTime;

  DateTime _deliveryDate = DateTime.now();
  TimeOfDay _deliveryTime = TimeOfDay.now();

  @override
  void didPush() {
    super.didPush();
    _pushTime = DateTime.now();
    _createChargeBreakdown();
    DatadogSdk.instance.rum
        ?.succeedFeatureOperation(FeatureOperationNames.displayCheckout);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    _createChargeBreakdown();
  }

  Future<void> _createChargeBreakdown() async {
    final api = Provider.of<ShopistApi>(context);
    final cart = Provider.of<Cart>(context);

    breakdown = await cart.generateBreakdown(api);
    setState(() {});
  }

  void _promoApplyTapped() {
    breakdown = null;
    final cart = Provider.of<Cart>(context, listen: false);
    if (_controller.text.toLowerCase() == 'datadog') {
      cart.applyDiscount(0.25);
    } else {
      cart.applyDiscount(0.0);
    }
  }

  void _checkoutTapped() {
    _checkoutFuture = _performPurchase().then((_) {
      if (mounted) {
        setState(() {
          _checkoutFuture = null;
        });
      }
    });
    setState(() {});
  }

  void _pickDeliveryDate() async {
    final begin = DateTime.now();
    final end = begin.add(const Duration(days: 30));
    final newdate = await showDatePicker(
      context: context,
      initialDate: _deliveryDate,
      firstDate: begin,
      lastDate: end,
    );
    if (newdate != null) {
      setState(() {
        _deliveryDate = newdate;
      });
    }
  }

  void _pickDeliveryTime() async {
    final newTime =
        await showTimePicker(context: context, initialTime: _deliveryTime);
    if (newTime != null) {
      setState(() {
        _deliveryTime = newTime;
      });
    }
  }

  Future<void> _performPurchase() async {
    final cart = Provider.of<Cart>(context, listen: false);
    if (cart.items.isNotEmpty) {
      DatadogSdk.instance.rum?.addAttribute('hasPurchased', true);
      if (_pushTime != null) {
        final duration = DateTime.now().difference(_pushTime!);
        final time = duration.inMilliseconds / 1000;
        globalLogger?.info('Pay tapped in ${time.toStringAsFixed(2)} seconds');
      }

      final api = Provider.of<ShopistApi>(context, listen: false);
      final payment = Payment(checkout: Checkout.random());

      try {
        randomException();
        await api.checkout(payment, null);
        DatadogSdk.instance.rum?.addAction(RumActionType.custom, 'Purchase',
            {'purchaseAmount': breakdown!.total});
        await _showSimpleAlert('Nice!', 'Your order has been placed!');
        cart.clear();
        Navigator.of(context).pop();
      } on ShopistApiException {
        DatadogSdk.instance.rum
            ?.addAction(RumActionType.custom, 'Purchase failed');
        await _showSimpleAlert(
            'Uh oh..', 'Sorry, there was an error processing your request.');
      }
    }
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

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('MMM d, y');
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              ChargeBreakdownWidget(chargeBreakdown: breakdown),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      decoration:
                          const InputDecoration(label: Text('Promo Code')),
                    ),
                  ),
                  GestureDetector(
                    onTap: _promoApplyTapped,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                          color: Colors.black,
                          borderRadius: BorderRadius.all(Radius.circular(8))),
                      child: Center(
                        child: Text(
                          'Apply',
                          style: theme.textTheme.bodyLarge!
                              .copyWith(color: Colors.white),
                        ),
                      ),
                    ),
                  )
                ],
              ),
              Expanded(child: Container()),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Delivery Date:',
                      style: theme.textTheme.bodyLarge,
                    ),
                  ),
                  ElevatedButton(
                    onPressed: _pickDeliveryDate,
                    child: Text(dateFormat.format(_deliveryDate)),
                  ),
                  ElevatedButton(
                    onPressed: _pickDeliveryTime,
                    child: Text(_deliveryTime.format(context)),
                  )
                ],
              ),
              GestureDetector(
                onTap: _checkoutFuture == null ? _checkoutTapped : null,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.all(Radius.circular(8))),
                  child: AnimatedSize(
                    key: _buttonKey,
                    duration: const Duration(milliseconds: 200),
                    child: _checkoutFuture == null
                        ? Center(
                            child: Text(
                              'Checkout',
                              style: theme.textTheme.bodyLarge!
                                  .copyWith(color: Colors.white),
                            ),
                          )
                        : const CircularProgressIndicator(
                            color: Colors.white,
                          ),
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}

class ChargeBreakdownWidget extends StatelessWidget {
  final ChargeBreakdown? chargeBreakdown;

  const ChargeBreakdownWidget({Key? key, required this.chargeBreakdown})
      : super(key: key);

  Widget chargeRow(BuildContext context, String name, double? amount) {
    final theme = Theme.of(context);
    final textStyle = theme.textTheme.titleLarge;
    final titleStyle = textStyle?.copyWith(fontWeight: FontWeight.bold);
    return Container(
      padding: const EdgeInsets.fromLTRB(0, 20, 0, 20),
      child: Row(
        children: [
          Expanded(
            child: Text(
              name,
              style: titleStyle,
            ),
          ),
          if (amount != null)
            Text(
              currencyFormatter.format(amount),
              style: textStyle,
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        chargeRow(context, 'Subtotal', chargeBreakdown?.orderValue),
        const _Separator(),
        chargeRow(context, 'Tax', chargeBreakdown?.tax),
        const _Separator(),
        chargeRow(context, 'Shipping', chargeBreakdown?.shipping),
        const _Separator(),
        chargeRow(context, 'Discount', chargeBreakdown?.discount),
        const _Separator(),
        chargeRow(context, 'Total', chargeBreakdown?.total),
      ],
    );
  }
}

class _Separator extends StatelessWidget {
  const _Separator();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 0.5,
      decoration: const BoxDecoration(color: Colors.grey),
    );
  }
}
