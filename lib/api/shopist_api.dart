// Unless explicitly stated otherwise all files in this repository are licensed under the Apache License Version 2.0.
// This product includes software developed at Datadog (https://www.datadoghq.com/).
// Copyright 2019-2022 Datadog, Inc.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:datadog_flutter_plugin/datadog_flutter_plugin.dart';
import 'package:http/http.dart' as http;

import '../main.dart';
import '../testing_components/scenario.dart';
import '../testing_components/sleeps.dart';
import 'models.dart';
import 'product_details.dart';

class ShopistApi {
  final Random _random = Random();

  final String shopistDomain;
  final Scenario? scenario;

  late final String featureFlagEvaluation;

  final Map<int, ProductDetails> _productDetailsCache = {};
  final Map<int, bool> _favoriteCache = {};

  ShopistApi(this.shopistDomain, this.scenario) {
    final featureVariants = ['control', 'version_a', 'version_b'];
    featureFlagEvaluation = featureVariants[_random.nextInt(3)];
  }

  Future<List<Category>> getCategories() async {
    var url = Uri.https(shopistDomain, 'categories.json');
    var response = await http.get(url);
    if (response.isSuccess) {
      var jsonBody = json.decode(response.body) as List;
      return jsonBody.map((e) => Category.fromJson(e)).toList();
    }

    throw Exception('Request failed. Returned ${response.statusCode}');
  }

  Future<List<Product>> getProducts(Category category) async {
    var url = Uri.https(shopistDomain, 'category_${category.id}.json');
    var response = await http.get(url);
    if (response.isSuccess) {
      var jsonBody = json.decode(response.body) as List;
      return jsonBody.map((e) => Product.fromJson(e)).toList();
    }

    return [];
  }

  FutureOr<ProductDetails> getProductDetails(Product product) {
    if (_productDetailsCache[product.id] case final details?) {
      return details;
    }

    final details = ProductDetails.random();
    _productDetailsCache[product.id] = details;
    return details;
  }

  bool isFavorite(Product product) {
    return _favoriteCache[product.id] ?? false;
  }

  bool setIsFavorite(Product product, bool favorite) {
    return _favoriteCache[product.id] = favorite;
  }

  Future<PaymentResponse> checkout(Payment payment, String? couponCode) async {
    final queryParameters = <String, String>{
      if (couponCode != null) 'coupon_code': couponCode,
    };
    final headers = {
      HttpHeaders.contentTypeHeader: 'application/json',
    };
    var checkoutJson = json.encode(payment.toJson());

    var url = Uri.https('api.$shopistDomain', 'checkout.json', queryParameters);
    var response = await http.post(url, headers: headers, body: checkoutJson);
    crashRandomly();
    if (response.isSuccess) {
      var jsonBody = json.decode(response.body) as Map<String, dynamic>;
      return PaymentResponse.fromJson(jsonBody);
    } else {
      throw ShopistApiException();
    }
  }

  Future<void> fakeFetchingShippingAndTax() async {
    final url = Uri.https('api.$shopistDomain', 'shipping_tax.json');
    await unblockedSleep(SleepDuration.short);
    final resourceKey = url.pathSegments.join();
    DatadogSdk.instance.rum
        ?.startResource(resourceKey, RumHttpMethod.get, url.toString());
    await unblockedSleep(SleepDuration.short);

    if (scenario?.hasErrors ?? false) {
      DatadogSdk.instance.rum?.stopResourceWithErrorInfo(resourceKey,
          'Shipping and taxes cannot be fetched from server', 'NetworkError');
    } else {
      DatadogSdk.instance.rum
          ?.stopResource(resourceKey, 200, RumResourceType.native);
    }
  }

  Future<void> fakeUpdateInfoCall() async {
    final url = Uri.https('api.$shopistDomain', 'update_info');
    await unblockedSleep(SleepDuration.short);
    final resourceKey = url.pathSegments.join();
    DatadogSdk.instance.rum
        ?.startResource(resourceKey, RumHttpMethod.post, url.toString());
    await unblockedSleep(SleepDuration.medium);

    if (scenario?.hasErrors ?? false) {
      DatadogSdk.instance.rum?.stopResourceWithErrorInfo(
          resourceKey, 'Info cannot be updated via server', 'NetworkError');
    } else {
      DatadogSdk.instance.rum?.stopResource(resourceKey, 200,
          RumResourceType.native, _random.nextInt(3072) + 1024);
    }
  }

  Future<void> fakeFetchFontCall() async {
    final url =
        Uri.https('api.$shopistDomain', 'fonts/crimsontext_regular.ttf');
    await unblockedSleep(SleepDuration.short);
    final resourceKey = url.pathSegments.join();
    DatadogSdk.instance.rum
        ?.startResource(resourceKey, RumHttpMethod.get, url.toString());
    await unblockedSleep(SleepDuration.long);

    if (scenario?.hasErrors ?? false) {
      DatadogSdk.instance.rum?.stopResourceWithErrorInfo(resourceKey,
          'Custom font cannot be fetched from server', 'NetworkError');
    } else {
      DatadogSdk.instance.rum?.stopResource(resourceKey, 200,
          RumResourceType.font, (_random.nextInt(128) + 128) * 1000);
    }
  }
}

class ShopistApiException implements Exception {}

extension StatusExtension on http.Response {
  bool get isSuccess => statusCode >= 200 && statusCode < 300;
}
