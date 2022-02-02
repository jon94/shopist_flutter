// Unless explicitly stated otherwise all files in this repository are licensed under the Apache License Version 2.0.
// This product includes software developed at Datadog (https://www.datadoghq.com/).
// Copyright 2019-2022 Datadog, Inc.

import 'dart:io';

import 'package:datadog_sdk/datadog_sdk.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'shopist_app.dart';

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

    runApp(const ShopistApp());
  });
}
