// Unless explicitly stated otherwise all files in this repository are licensed under the Apache License Version 2.0.
// This product includes software developed at Datadog (https://www.datadoghq.com/).
// Copyright 2019-2022 Datadog, Inc.

import 'package:flutter/material.dart';

class ShopistScaffold extends StatelessWidget {
  final Widget? title;
  final Widget body;
  final BottomNavigationBar? bottomNavigationBar;

  const ShopistScaffold(
      {Key? key, this.title, required this.body, this.bottomNavigationBar})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: title,
      ),
      body: body,
      bottomNavigationBar: bottomNavigationBar,
    );
  }
}
