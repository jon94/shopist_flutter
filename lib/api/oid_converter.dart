// Unless explicitly stated otherwise all files in this repository are licensed under the Apache License Version 2.0.
// This product includes software developed at Datadog (https://www.datadoghq.com/).
// Copyright 2019-2022 Datadog, Inc.

import 'package:json_annotation/json_annotation.dart';

class OidConverter extends JsonConverter<String?, Map<String, dynamic>> {
  const OidConverter();

  @override
  String? fromJson(Map<String, dynamic> json) {
    var oid = json['\$oid'];
    if (oid is String) {
      return oid;
    }
    return null;
  }

  @override
  Map<String, dynamic> toJson(String? object) {
    return {'\$oid': object ?? ''};
  }
}
