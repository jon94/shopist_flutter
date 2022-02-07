// Unless explicitly stated otherwise all files in this repository are licensed under the Apache License Version 2.0.
// This product includes software developed at Datadog (https://www.datadoghq.com/).
// Copyright 2019-2022 Datadog, Inc.

import 'dart:io';

import 'package:datadog_sdk/datadog_sdk.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'shopist_app.dart';
import 'testing_components/scenario.dart';

Scenario? scenario;

void main() async {
  await dotenv.load(mergeWith: Platform.environment);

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
  await DatadogSdk.runApp(ddConfig, () {
    DatadogSdk.instance.sdkVerbosity = Verbosity.debug;

    var rum = DatadogSdk.instance.rum;
    var user = scenario?.user;
    if (user != null) {
      DatadogSdk.instance
          .setUserInfo(id: user.id, name: user.name, email: user.email);
    }
    rum?.addAttribute('hasPurchased', false);
    rum?.addAttribute(
      'network.override.client.ip',
      user?.ipAddress ?? '127.0.0.1',
    );

    DatadogSdk.instance.logs
        ?.addTag('build_configuration', kDebugMode ? 'debug' : 'release');

    runApp(ShopistApp(scenario: scenario));
  });
}
