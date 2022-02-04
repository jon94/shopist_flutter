// Unless explicitly stated otherwise all files in this repository are licensed under the Apache License Version 2.0.
// This product includes software developed at Datadog (https://www.datadoghq.com/).
// Copyright 2019-2022 Datadog, Inc.

import 'package:datadog_sdk/datadog_sdk.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../api/models.dart';
import '../cart.dart';
import '../common_widgets/card_hero.dart';
import '../common_widgets/shopist_scaffold.dart';

class ProductScreen extends StatefulWidget {
  final Product product;

  const ProductScreen({
    Key? key,
    required this.product,
  }) : super(key: key);

  @override
  _ProductScreenState createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen>
    with RouteAware, DatadogRouteAwareMixin {
  bool isInCart = false;

  @override
  void didPush() {
    super.didPush();

    final cart = Provider.of<Cart>(context);
    setState(() {
      isInCart = cart.hasProduct(widget.product);
    });
  }

  void _addToCart() {
    final cart = Provider.of<Cart>(context, listen: false);
    if (cart.hasProduct(widget.product)) {
      cart.remove(widget.product);
      isInCart = false;
    } else {
      cart.add(widget.product);
      isInCart = true;
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ShopistScaffold(
      title: Text(widget.product.name),
      body: SingleChildScrollView(
        child: Column(
          children: [
            AspectRatio(
              aspectRatio: 4 / 3,
              child: CardHero(
                heroTag: widget.product.cover,
                imageUrl: widget.product.cover,
              ),
            ),
            Container(
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.product.name,
                    style: theme.textTheme.headline5,
                  ),
                  Text(
                    widget.product.formattedPrice,
                    style: theme.textTheme.headline5,
                  )
                ],
              ),
            ),
            ElevatedButton(
              onPressed: _addToCart,
              child: Text(isInCart ? 'Remove From Cart' : 'Add To Cart'),
            )
          ],
        ),
      ),
    );
  }
}
