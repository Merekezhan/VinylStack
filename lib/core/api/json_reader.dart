import 'dart:developer';

import 'package:flutter/foundation.dart';

import 'api_exception.dart';

class JsonReader {
  const JsonReader(this.json, this.path);

  final Map<String, dynamic> json;
  final String path;

  T requiredValue<T>(String key) {
    final value = json[key];

    if (value is T) {
      return value;
    }

    invalid(key, '$T', value);
  }

  T? optionalValue<T>(String key) {
    final value = json[key];

    if (value == null) {
      return null;
    }

    if (value is T) {
      return value;
    }

    invalid(key, '$T or null', value);
  }

  String string(String key) {
    return requiredValue<String>(key);
  }

  String? optionalString(String key) {
    return optionalValue<String>(key);
  }

  double? optionalDouble(String key) {
    return optionalValue<num>(key)?.toDouble();
  }

  List<dynamic> list(String key) {
    return requiredValue<List<dynamic>>(key);
  }

  List<dynamic>? optionalList(String key) {
    return optionalValue<List<dynamic>>(key);
  }

  Map<String, dynamic> object(String key) {
    return requiredValue<Map<String, dynamic>>(key);
  }

  Map<String, dynamic>? optionalObject(String key) {
    return optionalValue<Map<String, dynamic>>(key);
  }

  DateTime? optionalDate(String key) {
    final value = json[key];

    if (value == null || value == '') {
      return null;
    }

    if (value is String) {
      final date = DateTime.tryParse(value);

      if (date != null) {
        return date;
      }
    }

    if (value is num && value.isFinite) {
      final timestamp = value.toInt();

      final milliseconds = timestamp.abs() < 100000000000
          ? timestamp * 1000
          : timestamp;

      if (milliseconds.abs() <= 8640000000000000) {
        return DateTime.fromMillisecondsSinceEpoch(milliseconds, isUtc: true);
      }
    }

    invalid(key, 'ISO date or timestamp', value);
  }

  Never invalid(String key, String expected, Object? value) {
    final field = '$path.$key';

    final actual = value == null ? 'null' : value.runtimeType.toString();

    final message =
        'Invalid JSON field: $field. '
        'Expected $expected, received $actual.';

    if (kDebugMode) {
      log(message, name: 'json.validation');
    }

    throw BadResponseException(message);
  }
}
