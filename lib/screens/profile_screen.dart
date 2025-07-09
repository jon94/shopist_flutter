// Unless explicitly stated otherwise all files in this repository are licensed under the Apache License Version 2.0.
// This product includes software developed at Datadog (https://www.datadoghq.com/).
// Copyright 2025-Present Datadog, Inc.

import 'dart:collection';

import 'package:datadog_flutter_plugin/datadog_flutter_plugin.dart';
import 'package:datadog_inappwebview_tracking/datadog_inappwebview_tracking.dart';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:provider/provider.dart';

import '../api/shopist_api.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final GlobalKey _webViewKey = GlobalKey();
  @override
  Widget build(BuildContext context) {
    final api = Provider.of<ShopistApi>(context);
    return SafeArea(
      child: InAppWebView(
        key: _webViewKey,
        initialUserScripts: UnmodifiableListView([
          DatadogInAppWebViewUserScript(
            datadog: DatadogSdk.instance,
            allowedHosts: {api.shopistDomain},
          )
        ]),
        initialUrlRequest:
            URLRequest(url: WebUri('https://${api.shopistDomain}/profile')),
        onWebViewCreated: (controller) async {
          controller.trackDatadogEvents(DatadogSdk.instance);
        },
      ),
    );
  }
}
