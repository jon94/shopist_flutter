// Unless explicitly stated otherwise all files in this repository are licensed under the Apache License Version 2.0.
// This product includes software developed at Datadog (https://www.datadoghq.com/).
// Copyright 2019-2022 Datadog, Inc.

import 'package:collection/collection.dart';
import 'package:datadog_flutter_plugin/datadog_flutter_plugin.dart';
import 'package:flutter/material.dart';

import 'api/models.dart';
import 'api/shopist_api.dart';
import 'testing_components/sleeps.dart';

class CartRow {
  final Product product;
  int count;

  double get totalPrice => product.priceNumber * count;

  CartRow(this.product, this.count);
}

class ChargeBreakdown {
  final double orderValue;
  final double tax;
  final double shipping;
  final double? discount;
  final double total;

  ChargeBreakdown({
    required this.orderValue,
    required this.tax,
    required this.shipping,
    required this.discount,
    required this.total,
  });

  ChargeBreakdown.empty()
      : this(
          orderValue: 0.0,
          tax: 0.0,
          shipping: 0.0,
          discount: 0.0,
          total: 0.0,
        );
}

class Cart extends ChangeNotifier {
  static const taxPercent = 0.18;
  static const shippingPerItem = 10.0;

  final List<CartRow> _cartItems = [];

  UnmodifiableListView<CartRow> get items => UnmodifiableListView(_cartItems);

  void add(Product product) {
    if (hasProduct(product)) {
      return;
    }
    _cartItems.add(CartRow(product, 1));
    notifyListeners();
  }

  void remove(Product product) {
    _cartItems.removeWhere((row) => row.product == product);
    notifyListeners();
  }

  bool hasProduct(Product product) {
    return _cartItems.firstWhereOrNull((row) => row.product == product) != null;
  }

  void clear() {
    _cartItems.clear();
    notifyListeners();
  }

  void changeQuantity(Product product, int quantity) {
    var row = _cartItems.firstWhereOrNull((row) => row.product == product);
    if (row != null) {
      row.count = quantity;
      notifyListeners();
    }
  }

  Future<ChargeBreakdown> generateBreakdown(ShopistApi api) async {
    if (_cartItems.isEmpty) {
      return ChargeBreakdown.empty();
    }

    await api.fakeFetchingShippingAndTax();

    var tracer = DatadogSdk.instance.traces;
    final mainSpan = tracer?.startSpan('Cart computation');
    mainSpan?.setActive();

    final orderValueSpan = tracer?.startSpan('Order value computation');
    orderValueSpan?.setActive();

    final orderValue =
        _cartItems.map((e) => e.totalPrice).reduce((a, b) => a + b);
    orderValueSpan?.setTag('cart.orderValue', orderValue);
    await unblockedSleep(SleepDuration.short);
    orderValueSpan?.finish();

    final taxAndShippingSpan =
        tracer?.startSpan('Tax and shipping computation');
    final tax = taxPercent * orderValue;
    final totalProductCount =
        _cartItems.map((e) => e.count).reduce((a, b) => a + b);
    final shipping = totalProductCount * shippingPerItem;
    taxAndShippingSpan?.setTag('cart.tax', tax);
    taxAndShippingSpan?.setTag('cart.shipping', shipping);
    DatadogSdk.instance.rum?.addErrorInfo(
      'Tax&shipping cost cannot be calculated, default cost is used',
      RumErrorSource.source,
      attributes: {
        'tax': tax,
        'shipping': shipping,
      },
    );
    await unblockedSleep(SleepDuration.long);
    taxAndShippingSpan?.finish();

    final orderTotal = orderValue + tax + shipping;
    mainSpan?.setTag('cart.total', orderValue);
    mainSpan?.finish();

    return ChargeBreakdown(
      orderValue: orderValue,
      tax: tax,
      shipping: shipping,
      discount: null,
      total: orderTotal,
    );
  }
}
