// Unless explicitly stated otherwise all files in this repository are licensed under the Apache License Version 2.0.
// This product includes software developed at Datadog (https://www.datadoghq.com/).
// Copyright 2019-Present Datadog, Inc.

import 'dart:math';

import 'package:collection/collection.dart';
import 'package:datadog_flutter_plugin/datadog_flutter_plugin.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shopist_flutter/main.dart' as app;
import 'package:shopist_flutter/screens/cart_screen.dart';
import 'package:shopist_flutter/screens/catalog_screen.dart';
import 'package:shopist_flutter/screens/home_screen.dart';

import 'test_scenarios.dart';

Random _testRandom = Random();
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() async {
    app.scenario = null;
    await DatadogSdk.instance.flushAndDeinitialize();
  });

  for (var scenario in scenarios) {
    testWidgets("${scenario.user.name}'s Scenario", (tester) async {
      WidgetsFlutterBinding.ensureInitialized();

      await _initializeDatadog();
      app.scenario = scenario;
      app.main();
      await tester.pumpAndSettle();

      var itemCount = 0;
      while (itemCount < scenario.targetPurchasesCount) {
        try {
          if (!await tester.waitFor(find.byType(GridView))) {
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
    });
  }
}

Future<void> _initializeDatadog() async {
  await dotenv.load();

  var firstPartyHost = 'shopist.io';

  final ddConfig = DdSdkConfiguration(
    clientToken: dotenv.get('DD_CLIENT_TOKEN'),
    env: dotenv.get('DD_ENV'),
    trackingConsent: TrackingConsent.granted,
    firstPartyHosts: [firstPartyHost],
    trackHttpClient: true,
    loggingConfiguration: LoggingConfiguration(
      printLogsToConsole: true,
    ),
    tracingConfiguration: TracingConfiguration(),
    rumConfiguration: RumConfiguration(
      applicationId: dotenv.get('DD_APPLICATION_ID'),
    ),
  );

  DatadogSdk.instance.sdkVerbosity = Verbosity.verbose;

  await DatadogSdk.instance.initialize(ddConfig);
}

Future<void> _scrollRandomly(WidgetTester tester) async {
  final scrollTimes = _testRandom.nextInt(5);
  for (var i = 0; i < scrollTimes; ++i) {
    final scrollAmount = _testRandom.nextInt(500) + 150;
    final multiple = _testRandom.nextInt(3) == 0 ? 1 : -1;
    await tester.drag(
      find.byType(GridView),
      Offset(0, (scrollAmount * multiple).toDouble()),
    );
    // Let things settle
    await Future.delayed(const Duration(seconds: 1));
    await tester.pumpAndSettle();
  }
}

Future<void> _tapCategory(WidgetTester tester) async {
  final cards = find.byType(CategoryTile);
  final card = cards.random();
  await Scrollable.ensureVisible(tester.element(card), alignment: 0.5);
  await tester.tap(card);
  await tester.pumpAndSettle();
}

Future<void> _tapProduct(WidgetTester tester) async {
  final cards = find.byType(ProductCard);
  final card = cards.random();
  await Scrollable.ensureVisible(tester.element(card), alignment: 0.5);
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
  var button = find.widgetWithText(ElevatedButton, 'Add To Cart');
  if (button.evaluate().isNotEmpty) {
    await tester.tap(button);
    await tester.pumpAndSettle();
    return true;
  }
  return false;
}

Future<void> _checkout(WidgetTester tester) async {
  var cart = find.widgetWithIcon(IconButton, Icons.shopping_cart);
  await tester.tap(cart);
  await tester.pumpAndSettle();

  await tester.waitFor(find.byType(ChargeBreakdownWidget));
  await tester
      .tap(find.widgetWithIcon(FloatingActionButton, Icons.credit_card));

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
      print('Looking for $finder');
      final element = finder.evaluate().firstOrNull;
      if (element != null) {
        wasFound = condition != null ? condition(element) : true;
      }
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
