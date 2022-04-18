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

void main(List<String> args) async {
  final random = Random();
  final deviceIds = ['iPhone', 'emulator'];
  var numRuns = 5;

  if (args.isNotEmpty) {
    numRuns = int.tryParse(args[0]) ?? numRuns;
  }

  for (int i = 0; i < numRuns; ++i) {
    // Randomize platform
    final device = deviceIds[random.nextInt(deviceIds.length)];

    print('Starting crash scenario $i/$numRuns on $device');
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
    print('Finished scenario $i with exit code $exitCode');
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
}
