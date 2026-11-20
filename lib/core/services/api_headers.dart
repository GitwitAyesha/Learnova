class ApiHeaders {
  static Map<String, String> headerWithContentTypeJsonOnly() {
    return {
      "Content-Type": "application/json",
    };
  }

  static Map<String, String> headerWithTokenAndContentTypeJson(
      String token,
      ) {
    return {
      "Content-Type": "application/json",
      "Authorization": "Bearer $token",
    };
  }
}