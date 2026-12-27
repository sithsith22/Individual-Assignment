import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiResponse {
  static dynamic decode(http.Response response) {
    final body = response.body.trim();
    if (body.isEmpty) return null;
    return jsonDecode(body);
  }

  static dynamic data(dynamic decoded) {
    var value = decoded;
    while (value is Map && value.containsKey('data')) {
      value = value['data'];
    }
    return value;
  }

  static bool isSuccessful(http.Response response) {
    return response.statusCode >= 200 && response.statusCode < 300;
  }

  static String errorMessage(http.Response response) {
    dynamic decoded;
    try {
      decoded = decode(response);
    } on FormatException {
      decoded = null;
    }

    if (decoded is Map) {
      final message = decoded['message']?.toString().trim();
      if (message != null && message.isNotEmpty) return message;

      final errors = decoded['errors'];
      if (errors is Map) {
        for (final value in errors.values) {
          if (value is List && value.isNotEmpty) return value.first.toString();
          if (value != null) return value.toString();
        }
      }
    }

    return 'Request failed (${response.statusCode})';
  }
}
