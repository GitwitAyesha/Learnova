
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'api_headers.dart';
import 'local_storage.dart';

class ApiServices {

  Future<dynamic> getMethod(
      String completeUrl, {
        bool isAccessToken = false,
      }) async {

    final headers = await getHeaders(isAccessToken);

    http.Response response = await http.get(
      Uri.parse(completeUrl),
      headers: headers,
    ).timeout(const Duration(seconds: 15));

    return returnResponse(response);
  }

  Future<dynamic> postMethod(
      String completeUrl,
      Map<String, dynamic> apiBody, {
        bool isAccessToken = false,
      }) async {

    final headers = await getHeaders(isAccessToken);

    http.Response response = await http.post(
      Uri.parse(completeUrl),
      headers: headers,
      body: jsonEncode(apiBody),
    ).timeout(const Duration(seconds: 15));

    print("API URL: $completeUrl");
    print("Status Code: ${response.statusCode}");

    final responseData = response.body.isEmpty
        ? null
        : jsonDecode(response.body);

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      print("API Success: true");
      print("Response fields: ${responseData is Map ? responseData.keys.toList() : 'non-object response'}");
    } else {
      print("API Success: false");
      print("API Error Response: $responseData");
    }

    return returnResponse(response);
  }

}

  Future<dynamic> patchMethod(
      String completeUrl,
      Map<String, dynamic> apiBody, {
        bool isAccessToken = false,
      }) async {

    final headers = await getHeaders(isAccessToken);

    http.Response response = await http.patch(
      Uri.parse(completeUrl),
      headers: headers,
      body: jsonEncode(apiBody),
    ).timeout(const Duration(seconds: 15));

    return returnResponse(response);
  }

  Future<dynamic> deleteMethod(
      String completeUrl, {
        Map<String, dynamic>? apiBody,
        bool isAccessToken = false,
      }) async {

    final headers = await getHeaders(isAccessToken);

    http.Response response = await http.delete(
      Uri.parse(completeUrl),
      headers: headers,
      body: apiBody == null ? null : jsonEncode(apiBody),
    ).timeout(const Duration(seconds: 15));

    return returnResponse(response);
  }

  Future<Map<String, String>> getHeaders(
      bool isAccessToken,
      ) async {

    if (isAccessToken) {
      String? token = await LocalStorage.getToken();

      if (token == null || token.isEmpty) {
        throw Exception("Please login first");
      }

      return ApiHeaders.headerWithTokenAndContentTypeJson(
        token,
      );
    }

    return ApiHeaders.headerWithContentTypeJsonOnly();
  }

  dynamic returnResponse(http.Response response) {

    dynamic data;

    try {
      data = response.body.isEmpty
          ? null
          : jsonDecode(response.body);
    } on FormatException {
      throw Exception("Invalid server response");
    }

    switch (response.statusCode) {

      case 200:
      case 201:
      case 204:
        return data;

      case 400:
        throw Exception(getErrorMessage(data));

      case 401:
        throw Exception(getErrorMessage(data));

      case 403:
        throw Exception("Access forbidden");

      case 404:
        throw Exception("Not found");

      case 409:
        throw Exception(getErrorMessage(data));

      case 422:
        throw Exception(getErrorMessage(data));

      case 500:
        throw Exception("Internal Server Error");

      default:
        throw Exception(
          "Server error: ${response.statusCode}",
        );
    }
  }

  String getErrorMessage(dynamic data) {

    if (data is Map) {
      final detail = data["detail"];

      if (detail is String) {
        return detail;
      }

      if (detail is List) {
        return detail.map((error) {
          if (error is Map) {
            return error["msg"]?.toString()
                ?? "Validation error";
          }

          return error.toString();
        }).join(", ");
      }
    }

    return "Something went wrong";
  }

