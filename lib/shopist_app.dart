// Unless explicitly stated otherwise all files in this repository are licensed under the Apache License Version 2.0.
// This product includes software developed at Datadog (https://www.datadoghq.com/).
// Copyright 2019-2022 Datadog, Inc.

import 'package:datadog_flutter_plugin/datadog_flutter_plugin.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'api/shopist_api.dart';
import 'cart.dart';
import 'main.dart';
import 'screens/home_screen.dart';
import 'testing_components/scenario.dart';

class ShopistApp extends StatefulWidget {
  final Scenario? scenario;

  const ShopistApp({Key? key, this.scenario}) : super(key: key);

  @override
  _ShopistAppState createState() => _ShopistAppState();
}

class _ShopistAppState extends State<ShopistApp> {
  late DatadogNavigationObserver navigationObserver;
  late ShopistApi api;

  @override
  void initState() {
    super.initState();
    navigationObserver =
        DatadogNavigationObserver(datadogSdk: DatadogSdk.instance);
    api = ShopistApi('shopist.io', scenario);
  }

  @override
  Widget build(BuildContext context) {
    return DatadogNavigationObserverProvider(
      navObserver: navigationObserver,
      child: MultiProvider(
        providers: [
          Provider.value(value: api),
          ChangeNotifierProvider(create: (_) => Cart())
        ],
        child: RumUserActionDetector(
          rum: DatadogSdk.instance.rum,
          child: MaterialApp(
            title: 'Shopist',
            theme: ThemeData(primarySwatch: Colors.deepPurple),
            navigatorObservers: [
              navigationObserver,
            ],
            home: const HomeScreen(),
          ),
        ),
      ),
    );
  }
}
