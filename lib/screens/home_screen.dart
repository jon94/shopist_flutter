// Unless explicitly stated otherwise all files in this repository are licensed under the Apache License Version 2.0.
// This product includes software developed at Datadog (https://www.datadoghq.com/).
// Copyright 2019-2022 Datadog, Inc.

import 'package:badges/badges.dart' as badge;
import 'package:datadog_flutter_plugin/datadog_flutter_plugin.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../api/models.dart';
import '../api/shopist_api.dart';
import '../cart.dart';
import '../common_widgets/loading_widget.dart';
import '../main.dart';
import 'cart_screen.dart';
import 'dashboard_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with RouteAware, DatadogRouteAwareMixin {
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

  Widget _buildCurrentTab(BuildContext context) {
    return switch (_currentTab) {
      0 => const DashboardScreen(),
      1 => const CartScreen(),
      2 => const ProfileScreen(),
      _ => const Placeholder(),
    };
  }

  String _getTitle() {
    return switch (_currentTab) {
      0 => 'Couch Cache',
      1 => 'Cart',
      2 => 'Profile',
      _ => 'Unknown',
    }
        .toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<Cart>(context, listen: true);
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
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: badge.Badge(
              position: badge.BadgePosition.topEnd(top: -15, end: -10),
              badgeColor: Colors.redAccent,
              showBadge: cart.items.isNotEmpty,
              shape: badge.BadgeShape.circle,
              badgeContent: Text(
                cart.items.length > 9 ? '9+' : cart.items.length.toString(),
                style: const TextStyle(color: Colors.white),
              ),
              animationType: badge.BadgeAnimationType.scale,
              child: const Icon(Icons.shopping_cart),
            ),
            label: 'Cart',
          ),
          const BottomNavigationBarItem(
              icon: Icon(Icons.person), label: 'Profile'),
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
