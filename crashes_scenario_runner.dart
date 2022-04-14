// Unless explicitly stated otherwise all files in this repository are licensed under the Apache License Version 2.0.
// This product includes software developed at Datadog (https://www.datadoghq.com/).
// Copyright 2019-Present Datadog, Inc.

// ignore_for_file: avoid_print

// This file is a helper script to run multiple scenarios back to back, each one
// has a chance of crashing the app, which means the test will "fail" according
// to the test runner. We ignore the error and start another test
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
      'test',
      '-d',
      device,
      'integration_test/crash_random_scenario.dart',
    ]);
    //unawaited(process.stdout.pipe(stdout).onError((error, stackTrace) => null));
    var exitCode = await process.exitCode;
    print('Finished scenario $i with exit code $exitCode');
  }
}
