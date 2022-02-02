// Unless explicitly stated otherwise all files in this repository are licensed under the Apache License Version 2.0.
// This product includes software developed at Datadog (https://www.datadoghq.com/).
// Copyright 2019-2022 Datadog, Inc.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:transparent_image/transparent_image.dart';

import '../api/models.dart';
import '../api/shopist_api.dart';
import '../common_widgets/loading_widget.dart';
import '../common_widgets/shopist_scaffold.dart';
import 'catalog_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Future<List<Category>>? _loadingFuture;

  @override
  void initState() {
    super.initState();
    _loadingFuture = _fetchCategories();
  }

  Future<List<Category>> _fetchCategories() async {
    var api = Provider.of<ShopistApi>(context, listen: false);
    var categories = await api.getCategories();
    return categories;
  }

  void _onItemTapped(Category category) {
    Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => CatalogScreen(category: category)));
  }

  @override
  Widget build(BuildContext context) {
    return ShopistScaffold(
      title: const Text('Categories'),
      body: LoadingWidget(
        future: _loadingFuture!,
        builder: (context, List<Category> data) {
          return Container(
            padding: const EdgeInsets.all(8),
            child: GridView.builder(
              itemCount: data.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 1,
              ),
              itemBuilder: (context, i) => CategoryTile(
                category: data[i],
                onTap: () => _onItemTapped(data[i]),
              ),
            ),
          );
        },
      ),
    );
  }
}

class CategoryTile extends StatelessWidget {
  final Category category;
  final VoidCallback onTap;

  const CategoryTile({
    Key? key,
    required this.category,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      child: AspectRatio(
        aspectRatio: 4 / 3,
        child: GestureDetector(
          onTap: onTap,
          child: Stack(
            children: [
              Positioned.fill(
                child: Container(color: theme.splashColor),
              ),
              Positioned.fill(
                child: FadeInImage.memoryNetwork(
                  placeholder: kTransparentImage,
                  image: category.cover,
                  fit: BoxFit.cover,
                ),
              ),
              Center(
                child: Text(
                  category.title,
                  style:
                      theme.textTheme.headline3?.copyWith(color: Colors.white),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
