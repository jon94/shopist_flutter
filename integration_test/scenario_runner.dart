// Unless explicitly stated otherwise all files in this repository are licensed under the Apache License Version 2.0.
// This product includes software developed at Datadog (https://www.datadoghq.com/).
// Copyright 2019-Present Datadog, Inc.

import 'dart:math';

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopist_flutter/common_widgets/category_carousel.dart';
import 'package:shopist_flutter/common_widgets/product_card.dart';
import 'package:shopist_flutter/common_widgets/product_carousel.dart';
import 'package:shopist_flutter/screens/home_screen.dart';
import 'package:shopist_flutter/testing_components/scenario.dart';

Random _testRandom = Random();

Future<void> runScenario(WidgetTester tester, Scenario scenario) async {
  var itemCount = 0;
  while (itemCount < scenario.targetPurchasesCount) {
    try {
      if (!await tester.waitFor(find.byType(CategoryCarousel))) {
        // Scenario failure
        break;
      }

      await _scrollRandomly(tester);
      await _tapCategory(tester);
      if (!await tester.waitFor(find.byType(GridView))) {
        // Scenario failure
        break;
      }

      await _scrollRandomly(tester);
      await _tapProduct(tester);
      if (await _addToCart(tester)) {
        itemCount++;
      }

      await _returnHome(tester);

      if (itemCount == scenario.targetPurchasesCount) {
        await _checkout(tester);
      }
    } catch (e) {
      await _returnHome(tester);
    }
  }

  await Future.delayed(const Duration(seconds: 10));
}

Future<void> _scrollRandomly(WidgetTester tester) async {
  final scrollTimes = _testRandom.nextInt(5);
  for (var i = 0; i < scrollTimes; ++i) {
    final scrollAmount = _testRandom.nextInt(200) + 150;
    final multiple = _testRandom.nextInt(3) == 0 ? 1 : -1;

    final shouldDoHomeScroll =
        find.byType(ProductCarousel).evaluate().isNotEmpty;
    if (shouldDoHomeScroll) {
      switch (_testRandom.nextInt(3)) {
        case 0:
          final newArrivals =
              find.widgetWithText(ProductCarousel, 'NEW ARRIVALS');
          await Scrollable.ensureVisible(tester.element(newArrivals));
          await tester.drag(
            newArrivals,
            Offset((scrollAmount * multiple).toDouble(), 0),
          );
          break;
        case 1:
          final categories = find.byType(CategoryCarousel);
          await Scrollable.ensureVisible(tester.element(categories));
          await tester.drag(
            categories,
            Offset((scrollAmount * multiple).toDouble(), 0),
          );
          break;
        case 2:
          final featured =
              find.widgetWithText(ProductCarousel, 'FEATURED PRODUCTS');
          await Scrollable.ensureVisible(tester.element(featured));
          await tester.drag(
            featured,
            Offset((scrollAmount * multiple).toDouble(), 0),
          );
          break;
      }
    } else {
      await tester.drag(
        find.byType(GridView),
        Offset(0, (scrollAmount * multiple).toDouble()),
      );
    }
    // Let things settle
    await Future.delayed(const Duration(seconds: 1));
    await tester.pumpAndSettle();
  }
}

Future<void> _tapCategory(WidgetTester tester) async {
  final cards = find.byType(CategoryCard);
  final card = cards.random();
  await Scrollable.ensureVisible(
    tester.element(find.byType(CategoryCarousel)),
    alignment: 0.5,
    alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
  );
  await tester.pumpAndSettle();
  await Scrollable.ensureVisible(
    tester.element(card),
    alignment: 0.0,
    alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
  );
  await tester.ensureVisible(card);
  await tester.pumpAndSettle();
  await tester.tap(card);
  await tester.pumpAndSettle();
}

Future<void> _tapProduct(WidgetTester tester) async {
  final cards = find.byType(ProductCard);
  final card = cards.random();
  await Scrollable.ensureVisible(tester.element(card), alignment: 0.5);
  await tester.pumpAndSettle();
  await tester.tap(card);
  await tester.pumpAndSettle();
}

Future<void> _returnHome(WidgetTester tester) async {
  final home = find.byType(HomeScreen);
  while (home.evaluate().firstOrNull == null) {
    await tester.pageBack();
    await tester.pumpAndSettle();
  }
}

Future<bool> _addToCart(WidgetTester tester) async {
  var button = find.widgetWithIcon(CircleAvatar, Icons.add_shopping_cart);
  if (button.evaluate().isNotEmpty) {
    await tester.tap(button);
    await tester.pumpAndSettle();
    return true;
  }
  return false;
}

Future<void> _checkout(WidgetTester tester) async {
  var cart = find.byIcon(Icons.shopping_cart);
  await tester.tap(cart);
  await tester.pumpAndSettle();

  await tester.tap(find.text('Checkout'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Checkout'));

  await tester.waitFor(find.byType(AlertDialog));
  await tester.tap(find.widgetWithText(TextButton, 'Ok'));
  await tester.pumpAndSettle();
}

extension Waiter on WidgetTester {
  Future<bool> waitFor(
    Finder finder, [
    Duration timeout = const Duration(seconds: 30),
    bool Function(Element e)? condition,
  ]) async {
    var endTime = DateTime.now().add(timeout);
    bool wasFound = false;
    while (DateTime.now().isBefore(endTime) && !wasFound) {
      // ignore: avoid_print
      print('Looking for $finder');
      final element = finder.evaluate().firstOrNull;
      if (element != null) {
        wasFound = condition != null ? condition(element) : true;
      }
      // ignore: avoid_print
      print('... found: $wasFound');
      await pump();
      await Future.delayed(const Duration(milliseconds: 100));
    }

    return wasFound;
  }
}

extension RandomFinder on Finder {
  Finder random() {
    final length = evaluate().length;
    return at(_testRandom.nextInt(length));
  }
}
