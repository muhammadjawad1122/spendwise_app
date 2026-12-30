import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

/// An error returned by the server (or a network problem) with a readable message.
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  ApiException(this.message, [this.statusCode]);

  @override
  String toString() => message;
}

/// Talks to the backend. Adds the login token to every request and
/// unwraps the backend's { success, data, message } response.
class ApiClient {
  ApiClient._();
  static final ApiClient instance = ApiClient._();

  String? _token;
  void setToken(String? token) => _token = token;

  /// Called when the server says the token is no longer valid (401).
  void Function()? onUnauthorized;

  Uri _uri(String path, Map<String, String>? query) {
    final uri = Uri.parse('${ApiConfig.baseUrl}$path');
    return (query == null || query.isEmpty)
        ? uri
        : uri.replace(queryParameters: query);
  }

  Future<dynamic> get(String path, {Map<String, String>? query}) =>
      _send('GET', path, query: query);

  Future<dynamic> post(String path, {Object? body}) =>
      _send('POST', path, body: body);

  Future<dynamic> patch(String path, {Object? body}) =>
      _send('PATCH', path, body: body);

  Future<dynamic> delete(String path) => _send('DELETE', path);

  Future<dynamic> _send(
    String method,
    String path, {
    Map<String, String>? query,
    Object? body,
  }) async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (_token != null) headers['Authorization'] = 'Bearer $_token';

    final uri = _uri(path, query);
    final encoded = body == null ? null : jsonEncode(body);
    late http.Response res;

    try {
      switch (method) {
        case 'GET':
          res = await http.get(uri, headers: headers);
          break;
        case 'POST':
          res = await http.post(uri, headers: headers, body: encoded);
          break;
        case 'PATCH':
          res = await http.patch(uri, headers: headers, body: encoded);
          break;
        case 'DELETE':
          res = await http.delete(uri, headers: headers);
          break;
        default:
          throw ArgumentError('Unsupported method $method');
      }
    } catch (_) {
      throw ApiException(
          'Cannot reach the server. Check that the backend is running.');
    }

    dynamic json;
    try {
      json = res.body.isEmpty ? null : jsonDecode(res.body);
    } catch (_) {
      json = null;
    }

    if (res.statusCode >= 200 && res.statusCode < 300) {
      if (json is Map<String, dynamic>) return json['data'];
      return null;
    }

    var message = 'Something went wrong (${res.statusCode})';
    if (json is Map && json['message'] is String) {
      message = json['message'] as String;
    }

    // Expired / invalid token on a normal request: send the user back to login.
    if (res.statusCode == 401 && !path.startsWith('/api/auth/')) {
      onUnauthorized?.call();
    }
    throw ApiException(message, res.statusCode);
  }
}
