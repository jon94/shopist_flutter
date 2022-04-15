// Unless explicitly stated otherwise all files in this repository are licensed under the Apache License Version 2.0.
// This product includes software developed at Datadog (https://www.datadoghq.com/).
// Copyright 2019-2022 Datadog, Inc.

import 'package:json_annotation/json_annotation.dart';

part 'scenario.g.dart';

@JsonSerializable(explicitToJson: true)
class Scenario {
  static const String environmentKey = 'env_var.scenario';

  final String appVersion;
  final User user;
  final bool hasErrors;
  final int targetPurchasesCount;
  bool shouldCrash = false;

  Scenario({
    required this.appVersion,
    required this.user,
    required this.hasErrors,
    required this.targetPurchasesCount,
  });

  factory Scenario.fromJson(Map<String, dynamic> json) =>
      _$ScenarioFromJson(json);
  Map<String, dynamic> toJson() => _$ScenarioToJson(this);
}

enum Country {
  unitedStates,
  unitedKingdom,
  germany,
  ireland,
  india,
  southKorea,
  singapore,
  japan
}

extension CountryIp on Country {
  static const Map<Country, String> _ipAddressMap = {
    Country.unitedStates: '3.18.188.104',
    Country.unitedKingdom: '18.130.113.168',
    Country.germany: '18.195.155.52',
    Country.ireland: '63.35.33.198',
    Country.india: '13.234.54.8',
    Country.southKorea: '13.209.118.42',
    Country.singapore: '3.1.36.99',
    Country.japan: '52.192.175.207',
  };

  String get ipAddress {
    return _ipAddressMap[this] ?? '127.0.0.1';
  }
}

@JsonSerializable()
class User {
  final String name;
  final String id;
  final String ipAddress;
  final String email;

  User({
    required this.name,
    required this.id,
    required this.ipAddress,
    required this.email,
  });

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
  Map<String, dynamic> toJson() => _$UserToJson(this);
}
