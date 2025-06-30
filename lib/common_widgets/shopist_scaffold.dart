// Unless explicitly stated otherwise all files in this repository are licensed under the Apache License Version 2.0.
// This product includes software developed at Datadog (https://www.datadoghq.com/).
// Copyright 2019-2022 Datadog, Inc.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../cart.dart';
import '../main.dart';
import '../screens/cart_screen.dart';

class ShopistScaffold extends StatelessWidget {
  final Widget? title;
  final Widget body;
  final BottomNavigationBar? bottomNavigationBar;

  const ShopistScaffold(
      {Key? key, this.title, required this.body, this.bottomNavigationBar})
      : super(key: key);

  void _onCartTapped(BuildContext context) {
    crashRandomly();

    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      transitionDuration: const Duration(milliseconds: 300),
      barrierLabel: '',
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final curveVale = Curves.easeInOut.transform(animation.value) - 1.0;

        return Transform.translate(
          offset: Offset(0.0, curveVale * -1000),
          child: child,
        );
      },
      pageBuilder: (context, animation, secondaryAnimation) {
        return const CartScreen();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<Cart>(context);

    return Scaffold(
      appBar: AppBar(
        title: title,
        // actions: [
        //   badge.Badge(
        //     position: badge.BadgePosition.topEnd(top: 0, end: 3),
        //     badgeColor: Colors.redAccent,
        //     showBadge: cart.items.isNotEmpty,
        //     shape: badge.BadgeShape.circle,
        //     badgeContent: Text(
        //       cart.items.length > 9 ? '9+' : cart.items.length.toString(),
        //       style: const TextStyle(color: Colors.white),
        //     ),
        //     animationType: badge.BadgeAnimationType.scale,
        //     child: IconButton(
        //       onPressed: () => _onCartTapped(context),
        //       icon: const Icon(Icons.shopping_cart),
        //       tooltip: 'Open your cart',
        //     ),
        //   ),
        //],
      ),
      body: body,
      bottomNavigationBar: bottomNavigationBar,
    );
  }
}
