// Unless explicitly stated otherwise all files in this repository are licensed under the Apache License Version 2.0.
// This product includes software developed at Datadog (https://www.datadoghq.com/).
// Copyright 2019-2022 Datadog, Inc.

import 'dart:convert';

import 'package:http/http.dart' as http;

import 'models.dart';

class ShopistApi {
  final String shopistDomain;

  ShopistApi(this.shopistDomain);

  Future<List<Category>> getCategories() async {
    var url = Uri.parse('https://$shopistDomain/categories.json');
    var response = await http.get(url);
    if (response.statusCode >= 200 && response.statusCode < 300) {
      var jsonBody = json.decode(response.body) as List;
      return jsonBody.map((e) => Category.fromJson(e)).toList();
    }

    return [];
  }

  Future<List<Product>> getProducts(Category category) async {
    var url = Uri.parse('https://$shopistDomain/category_${category.id}.json');
    var response = await http.get(url);
    if (response.statusCode >= 200 && response.statusCode < 300) {
      var jsonBody = json.decode(response.body) as List;
      return jsonBody.map((e) => Product.fromJson(e)).toList();
    }

    return [];
  }
}
