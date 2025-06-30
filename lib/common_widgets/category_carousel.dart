// Unless explicitly stated otherwise all files in this repository are licensed under the Apache License Version 2.0.
// This product includes software developed at Datadog (https://www.datadoghq.com/).
// Copyright 2025-Present Datadog, Inc.

import 'package:flutter/material.dart';

import '../api/models.dart';
import 'scroll_listener.dart';

class CategoryCarousel extends StatelessWidget {
  final String title;
  final List<Category> items;

  const CategoryCarousel({Key? key, required this.title, required this.items})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 4,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title.toUpperCase()),
        SizedBox(
          height: 255,
          child: ScrollListener(
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: items.length,
              itemBuilder: (context, index) {
                final category = items[index];
                return CategoryCard(category: category);
              },
            ),
          ),
        ),
      ],
    );
  }
}

class CategoryCard extends StatelessWidget {
  final Category category;

  const CategoryCard({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    final boxWidth = MediaQuery.of(context).size.width / 1.3;
    final theme = Theme.of(context);
    return Container(
      width: boxWidth,
      margin: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        border: Border.all(width: 0.5, color: Colors.grey),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Column(
        children: [
          AspectRatio(
            aspectRatio: 1.6,
            child: Image.network(
              category.cover,
              fit: BoxFit.cover,
            ),
          ),
          Expanded(
            child: Align(
              alignment: Alignment.center,
              child: Text(
                category.title,
                style: theme.textTheme.headlineMedium,
              ),
            ),
          )
        ],
      ),
    );
  }
}
