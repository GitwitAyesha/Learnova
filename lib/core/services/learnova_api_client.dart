
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'api_endpoints.dart';
import 'local_storage.dart';

class LearnovaApiClient {

  // GET REQUEST
  Future<dynamic> get(
      String path, {
        Map<String, String>? query,
        bool authenticated = true,
      }) async {
    final uri = buildUri(path, query);

    final response = await http.get(
      uri,
      headers: await buildHeaders(authenticated),
    ).timeout(
      const Duration(seconds: 30),
    );

    return parseResponse(response);
  }

  // POST REQUEST
  Future<dynamic> post(
      String path,
      Map<String, dynamic> body, {
        bool authenticated = true,
      }) async {
    final uri = buildUri(path);

    final response = await http.post(
      uri,
      headers: await buildHeaders(authenticated),
      body: jsonEncode(body),
    ).timeout(
      const Duration(seconds: 30),
    );

    return parseResponse(response);
  }

  // PATCH REQUEST
  Future<dynamic> patch(
      String path,
      Map<String, dynamic> body, {
        Map<String, String>? query,
      }) async {
    final uri = buildUri(path, query);

    final response = await http.patch(
      uri,
      headers: await buildHeaders(true),
      body: jsonEncode(body),
    ).timeout(
      const Duration(seconds: 30),
    );

    return parseResponse(response);
  }

  // BUILD API URL
  Uri buildUri(
      String path, [
        Map<String, String>? query,
      ]) {
    final baseUrl = ApiEndpoints.baseUrl.replaceFirst(
      RegExp(r'/$'),
      '',
    );

    return Uri.parse('$baseUrl$path').replace(
      queryParameters: query,
    );
  }

  // AUTHENTICATION HEADERS
  Future<Map<String, String>> buildHeaders(
      bool authenticated,
      ) async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (authenticated) {
      final token = await LocalStorage.getToken();

      if (token == null || token.isEmpty) {
        throw Exception(
          'Session expired. Please login again.',
        );
      }

      headers['Authorization'] = 'Bearer $token';
    }

    return headers;
  }

  // HANDLE API RESPONSE
  dynamic parseResponse(http.Response response) {
    dynamic data;

    try {
      data = jsonDecode(response.body);
    } catch (e) {
      throw Exception(
        'Invalid server response (${response.statusCode})',
      );
    }

    // SUCCESS RESPONSE
    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      return data;
    }

    // ERROR RESPONSE
    String message = 'Request failed';

    if (data is Map && data['detail'] != null) {
      final detail = data['detail'];

      if (detail is String) {
        message = detail;
      } else {
        message = detail.toString();
      }
    }

    throw Exception(
      '$message (HTTP ${response.statusCode})',
    );
  }
}
