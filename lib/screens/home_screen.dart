// Unless explicitly stated otherwise all files in this repository are licensed under the Apache License Version 2.0.
// This product includes software developed at Datadog (https://www.datadoghq.com/).
// Copyright 2019-2022 Datadog, Inc.

import 'package:flutter/material.dart';

import '../api/models.dart';
import '../api/shopist_api.dart';

import 'loading_widget.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Future? _loadingFuture;
  List<Category>? _categories;

  @override
  void initState() {
    super.initState();
    _loadingFuture = _fetchCategories();
  }

  Future<void> _fetchCategories() async {
    var categories = await ShopistApi('shopist.io').getCategories();
    setState(() {
      _categories = categories;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Categories'),
      ),
      body: LoadingWidget(
        future: _loadingFuture!,
        child: Container(
          padding: const EdgeInsets.all(8),
          child: ListView.builder(
            itemCount: _categories?.length ?? 0,
            itemBuilder: (context, i) =>
                CategoryTile(category: _categories![i]),
          ),
        ),
      ),
    );
  }
}

class CategoryTile extends StatelessWidget {
  final Category category;

  const CategoryTile({
    Key? key,
    required this.category,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Text(category.title);
  }
}
