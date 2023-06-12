// Unless explicitly stated otherwise all files in this repository are licensed under the Apache License Version 2.0.
// This product includes software developed at Datadog (https://www.datadoghq.com/).
// Copyright 2019-2022 Datadog, Inc.

import 'package:datadog_flutter_plugin/datadog_flutter_plugin.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../api/models.dart';
import '../api/shopist_api.dart';
import '../cart.dart';
import '../common_widgets/card_hero.dart';
import '../common_widgets/shopist_scaffold.dart';
import '../main.dart';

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
  @override
  void didPush() {
    super.didPush();

    final api = Provider.of<ShopistApi>(context, listen: false);
    DatadogSdk.instance.rum?.addFeatureFlagEvaluation(
        'add_to_cart_button', api.featureFlagEvaluation);
  }

  void _addToCart() {
    final cart = Provider.of<Cart>(context, listen: false);
    if (cart.hasProduct(widget.product)) {
      cart.remove(widget.product);
    } else {
      cart.add(widget.product);
      crashRandomly();
    }
    DatadogSdk.instance.rum?.addAttribute('hasPurchased', false);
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
                    style: theme.textTheme.headlineSmall,
                  ),
                  Text(
                    widget.product.formattedPrice,
                    style: theme.textTheme.headlineSmall,
                  )
                ],
              ),
            ),
            ElevatedButton(
              onPressed: _addToCart,
              child: Consumer<Cart>(
                builder: (_, cart, __) => Text(cart.hasProduct(widget.product)
                    ? 'Remove From Cart'
                    : 'Add To Cart'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
