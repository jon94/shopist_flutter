// Unless explicitly stated otherwise all files in this repository are licensed under the Apache License Version 2.0.
// This product includes software developed at Datadog (https://www.datadoghq.com/).
// Copyright 2019-2022 Datadog, Inc.

import 'package:datadog_flutter_plugin/datadog_flutter_plugin.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../api/models.dart';
import '../api/shopist_api.dart';
import '../common_widgets/loading_widget.dart';
import '../common_widgets/product_card.dart';
import '../common_widgets/scroll_listener.dart';
import '../common_widgets/shopist_scaffold.dart';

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
                  crossAxisCount: 2,
                  childAspectRatio: 0.55,
                ),
                itemBuilder: (context, i) => ProductCard(
                  product: data[i],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
