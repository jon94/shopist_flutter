// Unless explicitly stated otherwise all files in this repository are licensed under the Apache License Version 2.0.
// This product includes software developed at Datadog (https://www.datadoghq.com/).
// Copyright 2025-Present Datadog, Inc.

import 'package:flutter/material.dart';

import '../api/models.dart';
import 'product_card.dart';
import 'scroll_listener.dart';

class ProductCarousel extends StatelessWidget {
  final String title;
  final List<Product> items;

  const ProductCarousel({Key? key, required this.title, required this.items})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 2,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title.toUpperCase()),
        SizedBox(
          height: 340,
          child: ScrollListener(
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: items.length,
              itemBuilder: (context, index) {
                final product = items[index];
                return ProductCard(product: product);
              },
            ),
          ),
        ),
      ],
    );
  }
}
