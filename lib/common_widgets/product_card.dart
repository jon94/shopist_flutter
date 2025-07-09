// Unless explicitly stated otherwise all files in this repository are licensed under the Apache License Version 2.0.
// This product includes software developed at Datadog (https://www.datadoghq.com/).
// Copyright 2025-Present Datadog, Inc.
import 'package:datadog_flutter_plugin/datadog_flutter_plugin.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../api/models.dart';
import '../api/product_details.dart';
import '../api/shopist_api.dart';
import '../cart.dart';
import '../main.dart';
import '../screens/product_screen.dart';
import 'card_hero.dart';
import 'loading_widget.dart';
import 'star_rating.dart';

class ProductCard extends StatefulWidget {
  final Product product;
  const ProductCard({super.key, required this.product});

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  Future<ProductDetails>? _loadingFuture;

  ProductDetails? _details;

  @override
  void initState() {
    super.initState();
    _loadingFuture = _fetchProductDetails();
  }

  Future<ProductDetails> _fetchProductDetails() async {
    var api = Provider.of<ShopistApi>(context, listen: false);
    _details = await api.getProductDetails(widget.product);
    return _details!;
  }

  void _setFavorite() {
    var api = Provider.of<ShopistApi>(context, listen: false);
    bool isFavorite = api.isFavorite(widget.product);

    setState(() {
      api.setIsFavorite(widget.product, !isFavorite);
    });
  }

  void _addToCart() async {
    final cart = Provider.of<Cart>(context, listen: false);
    cart.add(widget.product);
    crashRandomly();
  }

  void _onTap() {
    Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => ProductScreen(product: widget.product)));
  }

  @override
  Widget build(BuildContext context) {
    final boxWidth = MediaQuery.of(context).size.width / 2.0;
    final theme = Theme.of(context);
    const subtextStyle = TextStyle(fontSize: 9, color: Colors.grey);
    var api = Provider.of<ShopistApi>(context, listen: false);
    bool isFavorite = api.isFavorite(widget.product);
    return RumUserActionAnnotation(
      description: widget.product.name,
      child: GestureDetector(
        onTap: _onTap,
        child: Container(
          margin: const EdgeInsets.all(5),
          width: boxWidth,
          decoration: BoxDecoration(
            border: Border.all(width: 0.5, color: Colors.grey),
            borderRadius: BorderRadius.circular(5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 1.6,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: CardHero(
                        heroTag: widget.product.cover,
                        imageUrl: widget.product.cover,
                      ),
                    ),
                    Positioned(
                      right: 6,
                      top: 6,
                      child: GestureDetector(
                        onTap: _setFavorite,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(4),
                            color: Colors.white.withAlpha(200),
                          ),
                          child: Icon(
                            isFavorite ? Icons.favorite : Icons.favorite_border,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.product.name,
                        style: theme.textTheme.bodyLarge
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      Text('Product ID: #${widget.product.id}',
                          style: subtextStyle),
                      const SizedBox.square(
                        dimension: 4,
                      ),
                      LoadingWidget(
                        future: _loadingFuture!,
                        builder: (context, data) {
                          return Column(
                            spacing: 4,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              StarRating(
                                  rating: data.rating,
                                  numRatings: data.ratingCount),
                              _DetailItem(
                                title: 'Designer',
                                value: data.designerName,
                              ),
                              _DetailItem(
                                title: 'Materials & Finishes',
                                value: data.materials,
                              ),
                            ],
                          );
                        },
                      ),
                      Expanded(
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: Text(
                            widget.product.formattedPrice,
                            style: theme.textTheme.bodyLarge!
                                .copyWith(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                      _AddToCartButton(
                        onTap: _addToCart,
                      )
                    ],
                  ),
                ),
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
    const headingStyle = TextStyle(fontSize: 9);
    const subtextStyle = TextStyle(fontSize: 9, color: Colors.grey);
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

class _AddToCartButton extends StatefulWidget {
  final VoidCallback? onTap;

  const _AddToCartButton({required this.onTap});

  @override
  State<_AddToCartButton> createState() => _AddToCartButtonState();
}

class _AddToCartButtonState extends State<_AddToCartButton> {
  bool _addedState = false;

  void _onTap() async {
    widget.onTap?.call();
    setState(() {
      _addedState = true;
    });
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) {
      setState(() {
        _addedState = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: _onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
            color: _addedState ? Colors.green : Colors.black,
            borderRadius: const BorderRadius.all(Radius.circular(8))),
        child: Center(
          child: Text(
            _addedState ? 'Added to Cart' : 'Add to cart',
            style: theme.textTheme.bodyLarge!.copyWith(color: Colors.white),
          ),
        ),
      ),
    );
  }
}
