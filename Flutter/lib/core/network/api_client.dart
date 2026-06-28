import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/app_config.dart';

class ApiException implements Exception {
  final String message;
  final int statusCode;
  final Map<String, dynamic>? errors;

  ApiException({
    required this.message,
    required this.statusCode,
    this.errors,
  });

  @override
  String toString() => message;
}

class ApiClient {
  Map<String, String> _headers(String? token) {
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  Map<String, String>? _query(Map<String, dynamic>? source) {
    if (source == null || source.isEmpty) return null;

    final result = <String, String>{};
    source.forEach((key, value) {
      if (value != null && value.toString().trim().isNotEmpty) {
        result[key] = value.toString();
      }
    });

    return result.isEmpty ? null : result;
  }

  Future<dynamic> get(
    String path, {
    String? token,
    Map<String, dynamic>? queryParameters,
  }) async {
    final uri = Uri.parse('${AppConfig.baseUrl}$path').replace(
      queryParameters: _query(queryParameters),
    );

    try {
      final response = await http
          .get(uri, headers: _headers(token))
          .timeout(AppConfig.timeout);

      return _handleResponse(response);
    } on TimeoutException {
      throw ApiException(
        message: 'انتهت مهلة الاتصال بالخادم.',
        statusCode: 408,
      );
    }
  }

  Future<dynamic> post(
    String path, {
    String? token,
    Map<String, dynamic>? body,
  }) async {
    final uri = Uri.parse('${AppConfig.baseUrl}$path');

    try {
      final response = await http
          .post(
            uri,
            headers: _headers(token),
            body: jsonEncode(body ?? {}),
          )
          .timeout(AppConfig.timeout);

      return _handleResponse(response);
    } on TimeoutException {
      throw ApiException(
        message: 'انتهت مهلة الاتصال بالخادم.',
        statusCode: 408,
      );
    }
  }

  Future<dynamic> patch(
    String path, {
    String? token,
    Map<String, dynamic>? body,
  }) async {
    final uri = Uri.parse('${AppConfig.baseUrl}$path');

    try {
      final response = await http
          .patch(
            uri,
            headers: _headers(token),
            body: jsonEncode(body ?? {}),
          )
          .timeout(AppConfig.timeout);

      return _handleResponse(response);
    } on TimeoutException {
      throw ApiException(
        message: 'انتهت مهلة الاتصال بالخادم.',
        statusCode: 408,
      );
    }
  }

  dynamic _handleResponse(http.Response response) {
    final dynamic payload =
        response.body.isEmpty ? <String, dynamic>{} : jsonDecode(response.body);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return payload;
    }

    throw ApiException(
      message: _extractMessage(payload) ?? 'حدث خطأ غير متوقع.',
      statusCode: response.statusCode,
      errors: payload is Map<String, dynamic>
          ? payload['errors'] as Map<String, dynamic>?
          : null,
    );
  }

  String? _extractMessage(dynamic payload) {
    if (payload is Map<String, dynamic>) {
      if (payload['message'] != null) {
        return payload['message'].toString();
      }

      final errors = payload['errors'];
      if (errors is Map<String, dynamic> && errors.isNotEmpty) {
        final firstValue = errors.values.first;
        if (firstValue is List && firstValue.isNotEmpty) {
          return firstValue.first.toString();
        }
        return firstValue.toString();
      }
    }

    return null;
  }
}
