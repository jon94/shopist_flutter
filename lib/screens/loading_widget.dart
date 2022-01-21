// Unless explicitly stated otherwise all files in this repository are licensed under the Apache License Version 2.0.
// This product includes software developed at Datadog (https://www.datadoghq.com/).
// Copyright 2019-2022 Datadog, Inc.

import 'package:flutter/material.dart';

class LoadingWidget extends StatelessWidget {
  final Future future;
  final Widget child;

  const LoadingWidget({
    Key? key,
    required this.future,
    required this.child,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: future,
      builder: (context, snapshot) {
        return snapshot.connectionState == ConnectionState.done
            ? child
            : const Center(
                child: CircularProgressIndicator(),
              );
      },
    );
  }
}
