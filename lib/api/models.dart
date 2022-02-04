// Unless explicitly stated otherwise all files in this repository are licensed under the Apache License Version 2.0.
// This product includes software developed at Datadog (https://www.datadoghq.com/).
// Copyright 2019-2022 Datadog, Inc.

import 'dart:math';

import 'package:json_annotation/json_annotation.dart';

import 'oid_converter.dart';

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

@JsonSerializable(fieldRename: FieldRename.snake)
class Payment {
  final Checkout checkout;

  Payment({required this.checkout});

  factory Payment.fromJson(Map<String, dynamic> json) =>
      _$PaymentFromJson(json);
  Map<String, dynamic> toJson() => _$PaymentToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class Checkout {
  static final _rng = Random();

  final String cardNumber;
  final int cvc;
  final String exp;

  Checkout({
    required this.cardNumber,
    required this.cvc,
    required this.exp,
  });

  factory Checkout.random() {
    return Checkout(
      cardNumber: '${_random(16)}',
      cvc: _random(3),
      exp: '${_rng.nextInt(12) + 1}/${_rng.nextInt(10) + 23}',
    );
  }

  static int _random(int length) {
    // Because dart doesn't support 64-bit random, do this digit by digit
    int result = 0;
    for (int i = 0; i < length; ++i) {
      // First digit must be greater than 1 (last generated)
      int digit;
      if (i == length - 1) {
        digit = _rng.nextInt(9) + 1;
      } else {
        digit = _rng.nextInt(10);
      }
      result += digit * pow(10, i).toInt();
    }
    return result;
  }

  factory Checkout.fromJson(Map<String, dynamic> json) =>
      _$CheckoutFromJson(json);
  Map<String, dynamic> toJson() => _$CheckoutToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class PaymentResponse {
  @OidConverter()
  @JsonKey(name: '_id')
  final String? id;

  @OidConverter()
  final String? cartId;

  final String cardNumber;
  final int cvc;
  final String exp;
  final String email;
  final String createdAt;
  final String updatedAt;

  PaymentResponse({
    this.id,
    this.cartId,
    required this.cardNumber,
    required this.cvc,
    required this.exp,
    required this.email,
    required this.createdAt,
    required this.updatedAt,
  });

  factory PaymentResponse.fromJson(Map<String, dynamic> json) =>
      _$PaymentResponseFromJson(json);
  Map<String, dynamic> toJson() => _$PaymentResponseToJson(this);
}
