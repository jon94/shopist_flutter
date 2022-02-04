// Unless explicitly stated otherwise all files in this repository are licensed under the Apache License Version 2.0.
// This product includes software developed at Datadog (https://www.datadoghq.com/).
// Copyright 2019-2022 Datadog, Inc.

import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'models.dart';

class ShopistApi {
  final String shopistDomain;

  ShopistApi(this.shopistDomain);

  Future<List<Category>> getCategories() async {
    var url = Uri.parse('https://$shopistDomain/categories.json');
    var response = await http.get(url);
    if (response.isSuccess) {
      var jsonBody = json.decode(response.body) as List;
      return jsonBody.map((e) => Category.fromJson(e)).toList();
    }

    return [];
  }

  Future<List<Product>> getProducts(Category category) async {
    var url = Uri.parse('https://$shopistDomain/category_${category.id}.json');
    var response = await http.get(url);
    if (response.isSuccess) {
      var jsonBody = json.decode(response.body) as List;
      return jsonBody.map((e) => Product.fromJson(e)).toList();
    }

    return [];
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
    if (response.isSuccess) {
      var jsonBody = json.decode(response.body) as Map<String, dynamic>;
      return PaymentResponse.fromJson(jsonBody);
    } else {
      throw ShopistApiException();
    }
  }
}

class ShopistApiException implements Exception {}

extension StatusExtension on http.Response {
  bool get isSuccess => statusCode >= 200 && statusCode < 300;
}
