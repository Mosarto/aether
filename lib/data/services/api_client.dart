import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

class ApiException implements Exception {
  final int statusCode;
  final String message;

  ApiException(this.statusCode, this.message);

  @override
  String toString() =>
      'ApiException(statusCode: $statusCode, message: $message)';
}

class QuotaExceededException extends ApiException {
  QuotaExceededException() : super(429, 'daily_limit_exceeded');
}

class TimeoutApiException extends ApiException {
  TimeoutApiException() : super(408, 'request_timeout');
}

class ApiClient {
  ApiClient({
    this.baseUrl = const String.fromEnvironment(
      'AETHER_API_URL',
      defaultValue: 'http://localhost:8000',
    ),
    FirebaseAuth? auth,
    http.Client? client,
    this.defaultTimeout = const Duration(seconds: 30),
  }) : _auth = auth ?? FirebaseAuth.instance,
       _client = client ?? http.Client();

  final String baseUrl;
  final FirebaseAuth _auth;
  final http.Client _client;
  final Duration defaultTimeout;

  Future<dynamic> get(String path) async {
    debugPrint('[ApiClient] GET ${_buildUri(path)}');
    final response =
        await _sendAuthorizedRequest(
          (token) => _client.get(
            _buildUri(path),
            headers: _buildHeaders(token: token),
          ),
        ).timeout(
          defaultTimeout,
          onTimeout: () {
            debugPrint('[ApiClient] GET $path timed out after $defaultTimeout');
            throw TimeoutApiException();
          },
        );

    return _decodeResponse(response);
  }

  Future<Map<String, dynamic>> post(
    String path,
    Map<String, dynamic> body, {
    Duration? timeout,
  }) async {
    debugPrint('[ApiClient] POST ${_buildUri(path)}');
    final effectiveTimeout = timeout ?? defaultTimeout;
    final response =
        await _sendAuthorizedRequest(
          (token) => _client.post(
            _buildUri(path),
            headers: _buildHeaders(token: token, includeJsonContentType: true),
            body: jsonEncode(body),
          ),
        ).timeout(
          effectiveTimeout,
          onTimeout: () {
            debugPrint(
              '[ApiClient] POST $path timed out after $effectiveTimeout',
            );
            throw TimeoutApiException();
          },
        );

    final decoded = _decodeResponse(response);
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }

    throw ApiException(response.statusCode, 'invalid_response');
  }

  Future<void> delete(String path) async {
    final response =
        await _sendAuthorizedRequest(
          (token) => _client.delete(
            _buildUri(path),
            headers: _buildHeaders(token: token),
          ),
        ).timeout(
          defaultTimeout,
          onTimeout: () {
            debugPrint(
              '[ApiClient] DELETE $path timed out after $defaultTimeout',
            );
            throw TimeoutApiException();
          },
        );

    if (response.statusCode != 204) {
      _throwForResponse(response);
    }
  }

  Uri _buildUri(String path) {
    final normalizedBaseUrl = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    final normalizedPath = path.startsWith('/') ? path : '/$path';

    return Uri.parse('$normalizedBaseUrl$normalizedPath');
  }

  Future<http.Response> _sendAuthorizedRequest(
    Future<http.Response> Function(String? token) request,
  ) async {
    final token = await _getToken();
    var response = await request(token);
    debugPrint(
      '[ApiClient] Response: ${response.statusCode} (${response.body.length} bytes)',
    );

    if (response.statusCode == 401) {
      debugPrint('[ApiClient] Refreshing token...');
      final refreshedToken = await _getToken(forceRefresh: true);
      response = await request(refreshedToken);
      debugPrint(
        '[ApiClient] Retry response: ${response.statusCode} (${response.body.length} bytes)',
      );
    }

    if (response.statusCode >= 400) {
      _throwForResponse(response);
    }

    return response;
  }

  Future<String?> _getToken({bool forceRefresh = false}) async {
    final user = _auth.currentUser;
    return user?.getIdToken(forceRefresh);
  }

  Map<String, String> _buildHeaders({
    String? token,
    bool includeJsonContentType = false,
  }) {
    final headers = <String, String>{};

    if (includeJsonContentType) {
      headers['Content-Type'] = 'application/json';
    }

    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }

    return headers;
  }

  dynamic _decodeResponse(http.Response response) {
    if (response.body.isEmpty) {
      return <String, dynamic>{};
    }

    return jsonDecode(response.body);
  }

  Never _throwForResponse(http.Response response) {
    if (response.statusCode == 429) {
      throw QuotaExceededException();
    }

    throw ApiException(response.statusCode, _extractMessage(response));
  }

  String _extractMessage(http.Response response) {
    if (response.body.isEmpty) {
      return 'unknown_error';
    }

    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        final detail = decoded['detail'];
        if (detail is String && detail.isNotEmpty) {
          return detail;
        }

        if (detail is Map) {
          return detail['error']?.toString() ??
              detail['message']?.toString() ??
              detail.toString();
        }

        final message = decoded['message'];
        if (message is String && message.isNotEmpty) {
          return message;
        }
      }
    } catch (_) {
      // Fall through to raw body.
    }

    return response.body;
  }
}
