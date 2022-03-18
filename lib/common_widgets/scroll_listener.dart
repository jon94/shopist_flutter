// Unless explicitly stated otherwise all files in this repository are licensed under the Apache License Version 2.0.
// This product includes software developed at Datadog (https://www.datadoghq.com/).
// Copyright 2019-2022 Datadog, Inc.

import 'package:datadog_flutter_plugin/datadog_flutter_plugin.dart';
import 'package:flutter/material.dart';

class ScrollListener extends StatelessWidget {
  final Widget child;

  const ScrollListener({
    Key? key,
    required this.child,
  }) : super(key: key);

  String _directionString(AxisDirection direction) {
    switch (direction) {
      case AxisDirection.up:
        return 'Scroll Up';
      case AxisDirection.right:
        return 'Scroll Right';
      case AxisDirection.down:
        return 'Scroll Down';
      case AxisDirection.left:
        return 'Scroll Left';
    }
  }

  bool _onNotification(ScrollNotification notification) {
    if (notification is ScrollStartNotification) {
      var direction = notification.metrics.axisDirection;
      DatadogSdk.instance.rum?.startUserAction(
          RumUserActionType.scroll, _directionString(direction));
    } else if (notification is ScrollEndNotification) {
      var direction = notification.metrics.axisDirection;
      DatadogSdk.instance.rum?.stopUserAction(
          RumUserActionType.scroll, _directionString(direction));
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      child: child,
      onNotification: _onNotification,
    );
  }
}
