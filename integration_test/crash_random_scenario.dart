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
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shopist_flutter/main.dart' as app;
import 'package:shopist_flutter/testing_components/scenario.dart';

import 'scenario_runner.dart';
import 'test_scenarios.dart';

const didRunCrashScenarioKey = 'did_run_crash_scenario';

void main() async {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  var scenario = scenarios.randomElement();
  scenario.shouldCrash = true;

  tearDown(() async {
    final perfs = await SharedPreferences.getInstance();

    // If we finish the scenario, reset the crash bool.
    await perfs.setBool(didRunCrashScenarioKey, false);
  });

  testWidgets("${scenario.user.name}'s Crashing Scenario", (tester) async {
    WidgetsFlutterBinding.ensureInitialized();

    final perfs = await SharedPreferences.getInstance();
    final hasCrashed = perfs.getBool(didRunCrashScenarioKey) ?? false;

    if (hasCrashed) {
      app.main();
      final startWait = DateTime.now();
      while (DateTime.now().difference(startWait).inSeconds < 10) {
        await tester.pumpAndSettle();
      }
    } else {
      await _initializeDatadog(scenario);
      app.scenario = scenario;
      app.main();
      await perfs.setBool(didRunCrashScenarioKey, true);
      await tester.pumpAndSettle();

      await runScenario(tester, scenario);
    }
  });
}

Future<void> _initializeDatadog(Scenario scenario) async {
  await dotenv.load();

  var firstPartyHost = 'shopist.io';

  final ddConfig = DatadogConfiguration(
    clientToken: dotenv.get('DD_CLIENT_TOKEN'),
    env: dotenv.get('DD_ENV'),
    site: DatadogSite.us1,
    batchSize: BatchSize.small,
    uploadFrequency: UploadFrequency.frequent,
    nativeCrashReportEnabled: true,
    firstPartyHosts: [firstPartyHost],
    version: scenario.appVersion,
    loggingConfiguration: DatadogLoggingConfiguration(),
    rumConfiguration: DatadogRumConfiguration(
      applicationId: dotenv.get('DD_APPLICATION_ID'),
      traceSampleRate: 100.0,
      longTaskThreshold: 0.3,
      reportFlutterPerformance: true,
    ),
  )
    ..enableHttpTracking()
    ..enableSessionReplay(DatadogSessionReplayConfiguration(
      replaySampleRate: 1.0,
      imagePrivacyLevel: ImagePrivacyLevel.maskNone,
      textAndInputPrivacyLevel: TextAndInputPrivacyLevel.maskSensitiveInputs,
      touchPrivacyLevel: TouchPrivacyLevel.show,
    ));

  DatadogSdk.instance.sdkVerbosity = CoreLoggerLevel.debug;

  await DatadogSdk.instance.initialize(
    ddConfig,
    TrackingConsent.granted,
  );
}
