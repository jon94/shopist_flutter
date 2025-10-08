// Unless explicitly stated otherwise all files in this repository are licensed under the Apache License Version 2.0.
// This product includes software developed at Datadog (https://www.datadoghq.com/).
// Copyright 2019-2022 Datadog, Inc.

import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:datadog_flutter_plugin/datadog_flutter_plugin.dart';
import 'package:datadog_session_replay/datadog_session_replay.dart';
import 'package:datadog_tracking_http_client/datadog_tracking_http_client.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'api/crash_simulator.dart';
import 'shopist_app.dart';
import 'testing_components/scenario.dart';

Scenario? scenario;
final _random = Random();

Future<void> _initializeDatadog() async {
  await dotenv.load();
  var firstPartyHost = 'shopist.io';

  DatadogSdk.instance.sdkVerbosity = CoreLoggerLevel.debug;

  var endpoint = dotenv.maybeGet('DD_ENDPOINT');
  String? logsEndpoint;
  String? rumEndpoint;
  if (endpoint != null) {
    if (Platform.isIOS) {
      logsEndpoint = '$endpoint/api/v2/logs';
      rumEndpoint = '$endpoint/api/v2/rum';
    } else {
      logsEndpoint = endpoint;
      rumEndpoint = endpoint;
    }
  }

  final ddConfig = DatadogConfiguration(
    clientToken: dotenv.get('DD_CLIENT_TOKEN'),
    env: dotenv.get('DD_ENV'),
    site: DatadogSite.us1,
    firstPartyHosts: [firstPartyHost],
    batchSize: BatchSize.small,
    uploadFrequency: UploadFrequency.frequent,
    nativeCrashReportEnabled: true,
    loggingConfiguration:
        DatadogLoggingConfiguration(customEndpoint: logsEndpoint),
    rumConfiguration: DatadogRumConfiguration(
      applicationId: dotenv.get('DD_APPLICATION_ID'),
      traceSampleRate: 100.0,
      longTaskThreshold: 0.3,
      reportFlutterPerformance: true,
      customEndpoint: rumEndpoint,
    ),
    service: 'com.example.shopistFlutter',
  )
    ..enableHttpTracking()
    ..enableSessionReplay(DatadogSessionReplayConfiguration(
      replaySampleRate: 1.0,
      imagePrivacyLevel: ImagePrivacyLevel.maskNone,
      textAndInputPrivacyLevel: TextAndInputPrivacyLevel.maskSensitiveInputs,
      touchPrivacyLevel: TouchPrivacyLevel.show,
    ));

  return await DatadogSdk.instance
      .initialize(ddConfig, TrackingConsent.granted);
}

void crashRandomly() {
  final shouldCrash = scenario?.shouldCrash ?? false;
  if (shouldCrash && _random.nextInt(2) == 0) {
    Crasher().crash();
  }
}

DatadogLogger? globalLogger;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Manual initialization of Flutter error tracking. Done
  // by `DatadogSdk.runApp` normally, but done manually for this app.
  final originalOnError = FlutterError.onError;
  FlutterError.onError = (details) {
    DatadogSdk.instance.rum?.handleFlutterError(details);
    originalOnError?.call(details);
  };
  final platformOriginalOnError = PlatformDispatcher.instance.onError;
  PlatformDispatcher.instance.onError = (e, st) {
    DatadogSdk.instance.rum?.addErrorInfo(
      e.toString(),
      RumErrorSource.source,
      stackTrace: st,
    );
    return platformOriginalOnError?.call(e, st) ?? false;
  };

  // If we have a scenario, that means the tester has
  // initialized datadog and we don't need to.
  if (scenario == null) {
    await _initializeDatadog();
  } else {
    var user = scenario?.user;
    if (user != null) {
      DatadogSdk.instance
          .setUserInfo(id: user.id, name: user.name, email: user.email);
    }

    final rum = DatadogSdk.instance.rum;

    rum?.addAttribute('hasPurchased', false);
    rum?.addAttribute(
      'network.override.client.ip',
      user?.ipAddress ?? '127.0.0.1',
    );
  }

  globalLogger = DatadogSdk.instance.logs?.createLogger(
    DatadogLoggerConfiguration(),
  );

  globalLogger?.addTag('build_configuration', kDebugMode ? 'debug' : 'release');

  runApp(ShopistApp(scenario: scenario));
}
