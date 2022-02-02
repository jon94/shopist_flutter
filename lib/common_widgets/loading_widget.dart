// Unless explicitly stated otherwise all files in this repository are licensed under the Apache License Version 2.0.
// This product includes software developed at Datadog (https://www.datadoghq.com/).
// Copyright 2019-2022 Datadog, Inc.

import 'package:flutter/material.dart';

typedef LoadedBuilder<T> = Widget Function(BuildContext context, T data);

class LoadingWidget<T> extends StatelessWidget {
  final Future<T> future;
  final LoadedBuilder<T> builder;

  const LoadingWidget({
    Key? key,
    required this.future,
    required this.builder,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: future,
      builder: (context, snapshot) {
        return snapshot.connectionState == ConnectionState.done
            ? builder(context, snapshot.data as T)
            : const Center(
                child: CircularProgressIndicator(),
              );
      },
    );
  }
}
