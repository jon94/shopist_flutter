// Unless explicitly stated otherwise all files in this repository are licensed under the Apache License Version 2.0.
// This product includes software developed at Datadog (https://www.datadoghq.com/).
// Copyright 2019-Present Datadog, Inc.

import 'package:datadog_flutter_plugin/datadog_flutter_plugin.dart';
import 'package:datadog_session_replay/datadog_session_replay.dart';
import 'package:datadog_tracking_http_client/datadog_tracking_http_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shopist_flutter/main.dart' as app;
import 'package:shopist_flutter/testing_components/scenario.dart';

import 'scenario_runner.dart';
import 'test_scenarios.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() async {
    app.scenario = null;
    await DatadogSdk.instance.flushAndDeinitialize();
  });

  const scenarioNumber = int.fromEnvironment('scenarioNumber');
  var scenario = scenarios[scenarioNumber];

  testWidgets("${scenario.user.name}'s Scenario", (tester) async {
    WidgetsFlutterBinding.ensureInitialized();
    WidgetController.hitTestWarningShouldBeFatal = true;

    await _initializeDatadog(scenario);
    app.scenario = scenario;
    app.main();
    await tester.pumpAndSettle();

    await runScenario(tester, scenario);
  });
}

Future<void> _initializeDatadog(Scenario scenario) async {
  await dotenv.load();

  var firstPartyHost = 'shopist.io';

  final ddConfig = DatadogConfiguration(
    clientToken: dotenv.get('DD_CLIENT_TOKEN'),
    env: dotenv.get('DD_ENV'),
    site: DatadogSite.us1,
    version: scenario.appVersion,
    batchSize: BatchSize.small,
    uploadFrequency: UploadFrequency.frequent,
    nativeCrashReportEnabled: true,
    firstPartyHosts: [firstPartyHost],
    loggingConfiguration: DatadogLoggingConfiguration(),
    rumConfiguration: DatadogRumConfiguration(
      applicationId: dotenv.get('DD_APPLICATION_ID'),
      traceSampleRate: 100.0,
      reportFlutterPerformance: true,
      longTaskThreshold: 0.3,
    ),
  )
    ..enableHttpTracking()
    ..enableSessionReplay(
      DatadogSessionReplayConfiguration(
        replaySampleRate: 1.0,
        imagePrivacyLevel: ImagePrivacyLevel.maskNone,
        textAndInputPrivacyLevel: TextAndInputPrivacyLevel.maskSensitiveInputs,
        touchPrivacyLevel: TouchPrivacyLevel.show,
      ),
    );

  DatadogSdk.instance.sdkVerbosity = CoreLoggerLevel.debug;

  await DatadogSdk.instance.initialize(ddConfig, TrackingConsent.granted);
}
