// Unless explicitly stated otherwise all files in this repository are licensed under the Apache License Version 2.0.
// This product includes software developed at Datadog (https://www.datadoghq.com/).
// Copyright 2019-2022 Datadog, Inc.

import 'package:json_annotation/json_annotation.dart';

part 'models.g.dart';

@JsonSerializable()
class Category {
  final String id;
  final String title;
  final String cover;

  Category({
    required this.id,
    required this.title,
    required this.cover,
  });

  factory Category.fromJson(Map<String, dynamic> json) =>
      _$CategoryFromJson(json);
  Map<String, dynamic> toJson() => _$CategoryToJson(this);
}

@JsonSerializable()
class Product {
  final String name;
  final String price;
  final String cover;
  final int id;
  final bool isInStock;

  String get formattedPrice => '€$price';
  double get priceNumber => double.parse(price);

  Product({
    required this.name,
    required this.price,
    required this.cover,
    required this.id,
    required this.isInStock,
  });

  factory Product.fromJson(Map<String, dynamic> json) =>
      _$ProductFromJson(json);
  Map<String, dynamic> toJson() => _$ProductToJson(this);
}
