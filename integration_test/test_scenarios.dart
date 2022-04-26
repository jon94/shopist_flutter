// Unless explicitly stated otherwise all files in this repository are licensed under the Apache License Version 2.0.
// This product includes software developed at Datadog (https://www.datadoghq.com/).
// Copyright 2019-Present Datadog, Inc.

import 'dart:math';

import 'package:shopist_flutter/testing_components/scenario.dart';
import 'package:uuid/uuid.dart';

final _scenarioRandom = Random();

final scenarios = [
  Scenario(
    user: User(
      id: const Uuid().toString(),
      name: 'John Doe',
      email: 'john@doe.com',
      ipAddress: [Country.unitedStates, Country.unitedKingdom]
          .randomElement()
          .ipAddress,
    ),
    appVersion: '1.1',
    hasErrors: true,
    targetPurchasesCount: _scenarioRandom.nextInt(2) + 4,
  ),
  // Scenario(
  //   user: User(
  //     id: const Uuid().toString(),
  //     name: 'Jane Doe',
  //     email: 'jane@doe.com',
  //     ipAddress: Country.unitedStates.ipAddress,
  //   ),
  //   appVersion: '1.0',
  //   hasErrors: true,
  //   targetPurchasesCount: 2,
  // ),
  Scenario(
    user: User(
      id: const Uuid().toString(),
      name: 'Pat Doe',
      email: 'pat@doe.com',
      ipAddress: [Country.germany, Country.ireland].randomElement().ipAddress,
    ),
    appVersion: '1.2.2',
    hasErrors: false,
    targetPurchasesCount: _scenarioRandom.nextInt(2) + 2,
  ),
  Scenario(
    user: User(
      id: const Uuid().toString(),
      name: 'Sam Doe',
      email: 'sam@doe.com',
      ipAddress: Country.germany.ipAddress,
    ),
    appVersion: '1.2.1',
    hasErrors: true,
    targetPurchasesCount: 5,
  ),
  Scenario(
    user: User(
      id: const Uuid().toString(),
      name: 'Maynard Keenan',
      email: 'maynard@keenan.com',
      ipAddress: Country.unitedStates.ipAddress,
    ),
    appVersion: '1.2',
    hasErrors: true,
    targetPurchasesCount: 2,
  ),
  Scenario(
    user: User(
      id: const Uuid().toString(),
      name: 'Karina Round',
      email: 'karina@round.com',
      ipAddress: Country.unitedKingdom.ipAddress,
    ),
    appVersion: '1.2.2',
    hasErrors: false,
    targetPurchasesCount: 1,
  ),
  // Scenario(
  //   user: User(
  //     id: const Uuid().toString(),
  //     name: 'Till Lindemann',
  //     email: 'till@lindemann.com',
  //     ipAddress: Country.germany.ipAddress,
  //   ),
  //   appVersion: '1.0',
  //   hasErrors: true,
  //   targetPurchasesCount: 3,
  // ),
  Scenario(
    user: User(
      id: const Uuid().toString(),
      name: 'Bill Burr',
      email: 'bill@burr.com',
      ipAddress:
          [Country.unitedKingdom, Country.ireland].randomElement().ipAddress,
    ),
    appVersion: '1.2.2',
    hasErrors: false,
    targetPurchasesCount: 2,
  ),
  Scenario(
    user: User(
      id: const Uuid().toString(),
      name: 'Raj Kapoor',
      email: 'raj@kapoor.com',
      ipAddress: Country.india.ipAddress,
    ),
    appVersion: '1.1',
    hasErrors: false,
    targetPurchasesCount: 1,
  ),
  Scenario(
    user: User(
      id: const Uuid().toString(),
      name: 'Bong Joon Ho',
      email: 'bong.joon@ho.com',
      ipAddress: Country.southKorea.ipAddress,
    ),
    appVersion: '1.2.2',
    hasErrors: false,
    targetPurchasesCount: 2,
  ),
  Scenario(
    user: User(
      id: const Uuid().toString(),
      name: 'Fann Wong',
      email: 'fann@wong.com',
      ipAddress: Country.singapore.ipAddress,
    ),
    appVersion: '1.1',
    hasErrors: true,
    targetPurchasesCount: 1,
  ),
  Scenario(
    user: User(
      id: const Uuid().toString(),
      name: 'Hayao Miyazaki',
      email: 'hayao@miyazaki.com',
      ipAddress: Country.japan.ipAddress,
    ),
    appVersion: '1.2',
    hasErrors: true,
    targetPurchasesCount: 3,
  ),
  Scenario(
    user: User(
      id: const Uuid().toString(),
      name: 'Karen O',
      email: 'karen@o.com',
      ipAddress:
          [Country.unitedKingdom, Country.southKorea].randomElement().ipAddress,
    ),
    appVersion: '1.2.2',
    hasErrors: false,
    targetPurchasesCount: 1,
  ),
  Scenario(
    user: User(
      id: const Uuid().toString(),
      name: 'Hidetoshi Nakata',
      email: 'hidetoshi@makata.com',
      ipAddress: Country.japan.ipAddress,
    ),
    appVersion: '1.2.1',
    hasErrors: true,
    targetPurchasesCount: 1,
  ),
  Scenario(
    user: User(
      id: const Uuid().toString(),
      name: 'Saorise Ronan',
      email: 'saorise@ronan.com',
      ipAddress: Country.ireland.ipAddress,
    ),
    appVersion: '1.1',
    hasErrors: true,
    targetPurchasesCount: 2,
  ),
  Scenario(
    user: User(
      id: const Uuid().toString(),
      name: 'David Beckham',
      email: 'david@beckham.com',
      ipAddress:
          [Country.japan, Country.unitedStates].randomElement().ipAddress,
    ),
    appVersion: '1.2.2',
    hasErrors: false,
    targetPurchasesCount: 3,
  ),
];

extension RandomElement<T> on List<T> {
  T randomElement() {
    return elementAt(_scenarioRandom.nextInt(length));
  }
}
