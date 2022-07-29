// Unless explicitly stated otherwise all files in this repository are licensed under the Apache License Version 2.0.
// This product includes software developed at Datadog (https://www.datadoghq.com/).
// Copyright 2019-Present Datadog, Inc.

// ignore_for_file: avoid_print

// This file is a helper script to run multiple scenarios back to back, each one
// has a chance of crashing the app, which means the test will "fail" according
// to the test runner. We ignore the error and start another test
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

// Number of scenarios in test_scenarios.dart
const numScenarios = 14;

final random = Random();

Future<void> runScenario(int scenarioNumber, List<String> deviceIds) async {
  // Randomize platform
  final device = deviceIds[random.nextInt(deviceIds.length)];

  print('Starting scenario $scenarioNumber/$numScenarios on $device');
  final process = await Process.start('flutter', [
    'drive',
    '-d',
    device,
    '--driver',
    'test_driver/main_test.dart',
    '--target',
    'integration_test/shopist_scenario_test.dart',
    '--keep-app-running',
    '--dart-define=scenarioNumber=$scenarioNumber',
  ]);
  unawaited(process.stdout.transform(utf8.decoder).forEach(print));
  await process.exitCode;
}

Future<void> runCrashScenario(String device) async {
  final process = await Process.start('flutter', [
    'drive',
    '-d',
    device,
    '--driver',
    'test_driver/main_test.dart',
    '--target',
    'integration_test/crash_random_scenario.dart',
    '--keep-app-running'
  ]);
  unawaited(process.stdout.transform(utf8.decoder).forEach(print));
  var exitCode = await process.exitCode;
  print('Finished scenario with exit code $exitCode');
  if (exitCode > 0) {
    print('Restarting app to send crash...');
    final process = await Process.start('flutter', [
      'drive',
      '-d',
      device,
      '--no-build',
      '--driver',
      'test_driver/main_test.dart',
      '--target',
      'integration_test/crash_random_scenario.dart',
    ]);
    unawaited(process.stdout.transform(utf8.decoder).forEach(print));
    await process.exitCode;
  }
  print('Done.');
}

void main(List<String> args) async {
  final deviceIds = ['iPhone', 'emulator'];
  var numCrashRuns = 5;

  var crashScenariosOnly = false;
  for (var arg in args) {
    if (arg == '--crash-scenarios-only') {
      crashScenariosOnly = true;
      numCrashRuns = 1;
      continue;
    }
    final crashRunParam = int.tryParse(arg);
    if (crashRunParam != null) {
      numCrashRuns = crashRunParam;
    }
  }

  if (args.isNotEmpty) {
    numCrashRuns = int.tryParse(args[0]) ?? numCrashRuns;
  }

  if (!crashScenariosOnly) {
    // Run all of the normal runs first, run through all scenarios
    // but randomize the platform for each one
    for (int i = 0; i < numScenarios; ++i) {
      await runScenario(i, deviceIds);
    }
  }

  for (int i = 0; i < numCrashRuns; ++i) {
    // Randomize platform
    final device = deviceIds[random.nextInt(deviceIds.length)];

    print('Starting crash scenario $i/$numCrashRuns on $device');
    await runCrashScenario(device);
  }
}
