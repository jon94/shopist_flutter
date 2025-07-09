// Unless explicitly stated otherwise all files in this repository are licensed under the Apache License Version 2.0.
// This product includes software developed at Datadog (https://www.datadoghq.com/).
// Copyright 2019-2022 Datadog, Inc.

import 'package:datadog_flutter_plugin/datadog_flutter_plugin.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../api/models.dart';
import '../api/product_details.dart';
import '../api/shopist_api.dart';
import '../cart.dart';
import '../common_widgets/card_hero.dart';
import '../common_widgets/loading_widget.dart';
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
  Future<ProductDetails>? _loadingFuture;
  ProductDetails? _details;

  @override
  void didPush() {
    super.didPush();

    final api = Provider.of<ShopistApi>(context, listen: false);
    DatadogSdk.instance.rum?.addFeatureFlagEvaluation(
        'add_to_cart_button', api.featureFlagEvaluation);

    _loadingFuture = _loadProductDetails();
  }

  Future<ProductDetails>? _loadProductDetails() async {
    final api = Provider.of<ShopistApi>(context, listen: false);
    _details = await api.getProductDetails(widget.product);
    return _details!;
  }

  void _addToCart() {
    final cart = Provider.of<Cart>(context, listen: false);
    cart.add(widget.product);
    crashRandomly();
  }

  void _toggleFavorite() {
    var api = Provider.of<ShopistApi>(context, listen: false);
    bool isFavorite = api.isFavorite(widget.product);

    setState(() {
      api.setIsFavorite(widget.product, !isFavorite);
    });
  }

  @override
  Widget build(BuildContext context) {
    final api = Provider.of<ShopistApi>(context, listen: false);
    final theme = Theme.of(context);
    const subtextStyle = TextStyle(fontSize: 14, color: Colors.grey);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.product.name),
        actions: [
          IconButton(
            onPressed: _toggleFavorite,
            icon: Icon(
              api.isFavorite(widget.product)
                  ? Icons.favorite
                  : Icons.favorite_border,
            ),
          )
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              AspectRatio(
                aspectRatio: 4 / 3,
                child: CardHero(
                  heroTag: widget.product.cover,
                  imageUrl: widget.product.cover,
                ),
              ),
              LoadingWidget(
                future: _loadingFuture!,
                builder: (context, data) {
                  return Container(
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.all(16),
                    child: Stack(
                      children: [
                        Positioned(
                          right: 0,
                          top: 0,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                widget.product.formattedPrice,
                                style: theme.textTheme.headlineSmall,
                              ),
                              CircleAvatar(
                                backgroundColor: Colors.black,
                                child: IconButton(
                                  color: Colors.white,
                                  highlightColor: Colors.green,
                                  onPressed: _addToCart,
                                  icon: const Icon(
                                    Icons.add_shopping_cart,
                                  ),
                                ),
                              )
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 5,
                          children: [
                            Text('Product ID: #${widget.product.id}',
                                style: subtextStyle),
                            _DetailItem(
                              title: 'Designer',
                              value: data.designerName,
                            ),
                            _DetailItem(
                              title: 'Materials & Finishes',
                              value: data.materials,
                            ),
                            const Text('About'),
                            Text(data.description),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              )
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailItem extends StatelessWidget {
  final String title;
  final String value;

  const _DetailItem({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    const headingStyle = TextStyle(fontSize: 14);
    const subtextStyle = TextStyle(fontSize: 14, color: Colors.grey);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: headingStyle,
        ),
        Text(
          value,
          style: subtextStyle,
        ),
      ],
    );
  }
}
