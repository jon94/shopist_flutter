// Unless explicitly stated otherwise all files in this repository are licensed under the Apache License Version 2.0.
// This product includes software developed at Datadog (https://www.datadoghq.com/).
// Copyright 2019-2022 Datadog, Inc.

import 'package:datadog_sdk/datadog_sdk.dart';
import 'package:flutter/material.dart';

import 'screens/home_screen.dart';

class ShopistApp extends StatefulWidget {
  const ShopistApp({Key? key}) : super(key: key);

  @override
  _ShopistAppState createState() => _ShopistAppState();
}

class _ShopistAppState extends State<ShopistApp> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Shopist',
      theme: ThemeData(primarySwatch: Colors.deepPurple),
      home: const HomeScreen(),
      navigatorObservers: [DatadogNavigationObserver()],
    );
  }
}
