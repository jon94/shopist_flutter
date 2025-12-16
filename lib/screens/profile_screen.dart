// Unless explicitly stated otherwise all files in this repository are licensed under the Apache License Version 2.0.
// This product includes software developed at Datadog (https://www.datadoghq.com/).
// Copyright 2025-Present Datadog, Inc.

import 'package:datadog_flutter_plugin/datadog_flutter_plugin.dart';
import 'package:datadog_webview_tracking/datadog_webview_tracking.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../api/shopist_api.dart';
import '../feature_operations.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final WebViewController controller;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final api = Provider.of<ShopistApi>(context);

    // This Feature Operation is ended on the browser side
    DatadogSdk.instance.rum
        ?.startFeatureOperation(FeatureOperationNames.loadProfile);
    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..trackDatadogEvents(DatadogSdk.instance, [api.shopistDomain])
      ..loadRequest(Uri.parse('https://${api.shopistDomain}/profile'));
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: WebViewWidget(controller: controller),
    );
  }
}
