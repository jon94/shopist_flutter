// Unless explicitly stated otherwise all files in this repository are licensed under the Apache License Version 2.0.
// This product includes software developed at Datadog (https://www.datadoghq.com/).
// Copyright 2019-2022 Datadog, Inc.

import 'package:datadog_flutter_plugin/datadog_flutter_plugin.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:transparent_image/transparent_image.dart';

import '../api/models.dart';
import '../api/shopist_api.dart';
import '../common_widgets/loading_widget.dart';
import '../main.dart';
import '../testing_components/sleeps.dart';
import 'cart_screen.dart';
import 'catalog_screen.dart';
import 'dashboard_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static bool didLogCurrentScenario = false;

  int _currentTab = 0;
  Future<List<Category>>? _loadingFuture;

  @override
  void initState() {
    super.initState();
    _loadingFuture = _fetchCategories();

    if (!didLogCurrentScenario) {
      globalLogger?.debug('Displaying `HomeScreen` for the first time',
          attributes: {'current-scenario': scenario?.toJson()});
      didLogCurrentScenario = true;
    }
  }

  Future<List<Category>> _fetchCategories() async {
    var api = Provider.of<ShopistApi>(context, listen: false);
    var categories = await api.getCategories();
    return categories;
  }

  void _onItemTapped(Category category) {
    _performHeavyCalculations();
    Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => CatalogScreen(category: category)));
  }

  void _performHeavyCalculations() {
    // ignore: avoid_print
    print('❌ Blocking main thread at ${DateTime.now()}');
    blockedSleep(SleepDuration.medium);
    // ignore: avoid_print
    print('✅ Unblocking main thread!');
  }

  Widget _buildCurrentTab(BuildContext context) {
    return switch (_currentTab) {
      0 => const DashboardScreen(),
      1 => const CartScreen(),
      _ => const Placeholder(),
    };
  }

  String _getTitle() {
    return switch (_currentTab) {
      0 => 'Couch Cache',
      1 => 'Cart',
      _ => 'Unknown',
    }
        .toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _getTitle(),
          style: const TextStyle(
            fontFamily: 'Futura',
            fontWeight: FontWeight.bold,
            fontSize: 30,
          ),
        ),
      ),
      body: LoadingWidget(
        future: _loadingFuture!,
        builder: (context, List<Category> data) {
          return Container(
            padding: const EdgeInsets.all(8),
            child: _buildCurrentTab(context),
          );
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentTab,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
              icon: Icon(Icons.shopping_cart), label: 'Cart'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
        onTap: (value) {
          setState(() {
            _currentTab = value;
          });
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
        child: RumUserActionAnnotation(
          description: category.title,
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
                Positioned(
                  top: 30,
                  left: 20,
                  child: Text(
                    category.title,
                    style: theme.textTheme.displaySmall
                        ?.copyWith(color: Colors.white),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
