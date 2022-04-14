// Unless explicitly stated otherwise all files in this repository are licensed under the Apache License Version 2.0.
// This product includes software developed at Datadog (https://www.datadoghq.com/).
// Copyright 2019-Present Datadog, Inc.

import 'package:flutter/services.dart';

class Crasher {
  final methodChannel =
      const MethodChannel('com.datadoghq.shopistFlutter.crasher');

  Future<void> crash() async {
    await methodChannel.invokeMethod('crash', {});
  }
}
