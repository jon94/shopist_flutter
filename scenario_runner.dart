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

import 'package:args/args.dart';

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
  unawaited(process.stderr.transform(utf8.decoder).forEach(print));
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
    unawaited(process.stderr.transform(utf8.decoder).forEach(print));
    await process.exitCode;
  }
  print('Done.');
}

Future<Process> startLogsProcess(String device) async {
  print('Starting flutter logs process');
  final process = await Process.start('flutter', [
    'logs',
    '-d',
    device,
    '--clear',
  ]);

  unawaited(process.stdout.transform(utf8.decoder).forEach(print));
  return process;
}

Future<int> main(List<String> args) async {
  final argParser = ArgParser()
    ..addOption('platform', abbr: 'p')
    ..addFlag('crash-scenarios-only', defaultsTo: false);

  ArgResults argResults;
  try {
    argResults = argParser.parse(args);
  } on FormatException catch (e) {
    print('❌ ${e.message}');
    print(argParser.usage);
    return 1;
  }

  var numCrashRuns = 5;

  bool crashScenariosOnly = argResults['crash-scenarios-only'];
  if (argResults.rest.isNotEmpty) {
    final crashRunParam = int.tryParse(argResults.rest.first);
    if (crashRunParam != null) {
      numCrashRuns = crashRunParam;
    }
  }

  var deviceIds = ['iPhone', 'emulator'];
  if (argResults['platform'] != null) {
    if ((argResults['platform'] as String).toLowerCase() == 'ios') {
      deviceIds = ['iPhone'];
    } else if ((argResults['platform'] as String).toLowerCase() == 'android') {
      deviceIds = ['emulator'];
    }
  }

  final logsProcess = await startLogsProcess(deviceIds.first);

  if (!crashScenariosOnly) {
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

  logsProcess.kill();

  return 0;
}
