// Unless explicitly stated otherwise all files in this repository are licensed under the Apache License Version 2.0.
// This product includes software developed at Datadog (https://www.datadoghq.com/).
// Copyright 2019-2022 Datadog, Inc.

import 'dart:io';
import 'dart:math';

final Random _sleepRandom = Random();

enum SleepDuration { short, medium, long, reallyLong }

extension SleepDurationTiming on SleepDuration {
  int get randomTimingInMs {
    switch (this) {
      case SleepDuration.short:
        return _sleepRandom.nextInt(100);
      case SleepDuration.medium:
        return _sleepRandom.nextInt(300) + 50;
      case SleepDuration.long:
        return _sleepRandom.nextInt(300) + 200;
      case SleepDuration.reallyLong:
        return _sleepRandom.nextInt(10000) + 500;
    }
  }
}

Future<void> unblockedSleep(SleepDuration duration) {
  return Future.delayed(Duration(milliseconds: duration.randomTimingInMs));
}

void blockedSleep(SleepDuration duration) {
  final blockDuration = Duration(milliseconds: duration.randomTimingInMs);
  sleep(blockDuration);
}
