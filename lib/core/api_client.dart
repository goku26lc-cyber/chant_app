import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Result of one HTTP call. statusCode 0 means "no connection / timeout".
class ApiResponse {
  final int statusCode;
  final Map<String, dynamic>? json;
  const ApiResponse(this.statusCode, this.json);

  bool get isOk => statusCode >= 200 && statusCode < 300;
  bool get isNetworkError => statusCode == 0;
  bool get isUnauthorized => statusCode == 401;
  bool get isServerError => statusCode >= 500;
}

/// Small interface so the counting code can be unit-tested with a fake.
abstract class JapaApi {
  Future<ApiResponse> getJson(String path, {Map<String, String>? query});
  Future<ApiResponse> postJson(String path, Map<String, dynamic> body);
}

/// ONE place that knows the base URL, the login token and the timeouts.
/// Every screen should use this instead of calling http.post directly.
class ApiClient implements JapaApi {
  static const Duration _timeout = Duration(seconds: 15);

  /// Set the production URL at build time:
  ///   flutter build apk --dart-define=API_BASE_URL=https://api.yourdomain.com/myapp
  static const String _defaultBase = String.fromEnvironment('API_BASE_URL');

  Future<String> _base() async {
    final sh = await SharedPreferences.getInstance();
    final saved = sh.getString('url');
    final base = (saved != null && saved.isNotEmpty) ? saved : _defaultBase;
    return base.endsWith('/') ? base.substring(0, base.length - 1) : base;
  }

  Future<Map<String, String>> _headers() async {
    final sh = await SharedPreferences.getInstance();
    final token = sh.getString('token');
    return {
      'Content-Type': 'application/json; charset=utf-8',
      'Accept': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Token $token',
    };
  }

  Uri _uri(String base, String path, Map<String, String>? query) {
    final clean = path.startsWith('/') ? path.substring(1) : path;
    return Uri.parse('$base/$clean').replace(queryParameters: query);
  }

  ApiResponse _wrap(http.Response res) {
    Map<String, dynamic>? parsed;
    try {
      final decoded = jsonDecode(utf8.decode(res.bodyBytes)); // utf8: Sanskrit/Malayalam safe
      if (decoded is Map<String, dynamic>) parsed = decoded;
    } catch (_) {}
    return ApiResponse(res.statusCode, parsed);
  }

  @override
  Future<ApiResponse> getJson(String path, {Map<String, String>? query}) async {
    try {
      final res = await http
          .get(_uri(await _base(), path, query), headers: await _headers())
          .timeout(_timeout);
      return _wrap(res);
    } on SocketException {
      return const ApiResponse(0, null);
    } on TimeoutException {
      return const ApiResponse(0, null);
    } on http.ClientException {
      return const ApiResponse(0, null);
    }
  }

  @override
  Future<ApiResponse> postJson(String path, Map<String, dynamic> body) async {
    try {
      final res = await http
          .post(_uri(await _base(), path, null),
              headers: await _headers(), body: jsonEncode(body))
          .timeout(_timeout);
      return _wrap(res);
    } on SocketException {
      return const ApiResponse(0, null);
    } on TimeoutException {
      return const ApiResponse(0, null);
    } on http.ClientException {
      return const ApiResponse(0, null);
    }
  }
}
