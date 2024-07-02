// Unless explicitly stated otherwise all files in this repository are licensed under the Apache License Version 2.0.
// This product includes software developed at Datadog (https://www.datadoghq.com/).
// Copyright 2019-2022 Datadog, Inc.

import 'package:datadog_flutter_plugin/datadog_flutter_plugin.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../api/models.dart';
import '../api/shopist_api.dart';
import '../common_widgets/card_hero.dart';
import '../common_widgets/loading_widget.dart';
import '../common_widgets/scroll_listener.dart';
import '../common_widgets/shopist_scaffold.dart';
import 'product_screen.dart';

class CatalogScreen extends StatefulWidget {
  final Category category;

  const CatalogScreen({
    Key? key,
    required this.category,
  }) : super(key: key);

  @override
  _CatalogScreenState createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen>
    with RouteAware, DatadogRouteAwareMixin {
  Future<List<Product>>? _loadingFuture;

  @override
  void didPush() {
    super.didPush();
    _loadingFuture = _fetchProducts();
  }

  Future<List<Product>> _fetchProducts() async {
    var api = Provider.of<ShopistApi>(context, listen: false);
    var products = await api.getProducts(widget.category);
    return products;
  }

  void _productTapped(Product product) {
    Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => ProductScreen(product: product)));
  }

  @override
  Widget build(BuildContext context) {
    return ShopistScaffold(
      title: Text(widget.category.title),
      body: LoadingWidget(
        future: _loadingFuture!,
        builder: (context, List<Product> data) {
          return Container(
            padding: const EdgeInsets.all(8),
            child: ScrollListener(
              child: GridView.builder(
                itemCount: data.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 1,
                ),
                itemBuilder: (context, i) => ProductCard(
                  product: data[i],
                  onTap: () => _productTapped(data[i]),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;

  const ProductCard({
    Key? key,
    required this.product,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(12),
      child: AspectRatio(
        aspectRatio: 4 / 3,
        child: RumUserActionAnnotation(
          description: product.name,
          child: GestureDetector(
            onTap: onTap,
            child: Container(
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    offset: const Offset(0, 1),
                    blurRadius: 5,
                    color: Colors.grey.withOpacity(0.3),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Expanded(
                    flex: 3,
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: Container(color: theme.splashColor),
                        ),
                        Positioned.fill(
                          child: CardHero(
                            heroTag: product.cover,
                            imageUrl: product.cover,
                          ),
                        ),
                        Container(
                          alignment: Alignment.topRight,
                          padding: const EdgeInsets.all(8),
                          color: Colors.black.withAlpha(30),
                          child: Text(
                            product.isInStock ? 'IN STOCK' : 'SOLD OUT',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color:
                                  product.isInStock ? Colors.white : Colors.red,
                            ),
                          ),
                        )
                      ],
                    ),
                  ),
                  Expanded(
                    child: Container(
                      alignment: Alignment.topLeft,
                      padding: const EdgeInsets.all(12),
                      color: Colors.white,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product.name,
                            style: theme.textTheme.headlineSmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(product.formattedPrice),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
