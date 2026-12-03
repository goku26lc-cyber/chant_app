import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiHelper {
  static Future<String?> getBaseUrl() async {
    final SharedPreferences sh = await SharedPreferences.getInstance();
    return sh.getString('url');
  }

  static Future<String?> getToken() async {
    final SharedPreferences sh = await SharedPreferences.getInstance();
    return sh.getString('token');
  }

  static Future<Map<String, String>> getHeaders() async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Token $token',
    };
  }

  // GET request
  static Future<http.Response> get(String endpoint) async {
    final baseUrl = await getBaseUrl();
    final headers = await getHeaders();
    return http.get(
      Uri.parse('$baseUrl$endpoint'),
      headers: headers,
    );
  }

  // POST request (JSON)
  static Future<http.Response> post(String endpoint, Map<String, dynamic> body) async {
    final baseUrl = await getBaseUrl();
    final headers = await getHeaders();
    return http.post(
      Uri.parse('$baseUrl$endpoint'),
      headers: headers,
      body: jsonEncode(body),
    );
  }

  // POST with multipart (file upload)
  static Future<http.StreamedResponse> postMultipart(
      String endpoint,
      Map<String, String> fields,
      List<http.MultipartFile> files,
      ) async {
    final baseUrl = await getBaseUrl();
    final token = await getToken();

    final request = http.MultipartRequest('POST', Uri.parse('$baseUrl$endpoint'));
    request.fields.addAll(fields);
    request.files.addAll(files);

    if (token != null) {
      request.headers['Authorization'] = 'Token $token';
    }

    return request.send();
  }

  // Logout
  static Future<void> logout() async {
    final SharedPreferences sh = await SharedPreferences.getInstance();
    await sh.remove('token');
    await sh.remove('lid');
    await sh.setBool('is_logged_in', false);
  }
}