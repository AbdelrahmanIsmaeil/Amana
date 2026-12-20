import "dart:developer";

import "package:amana/features/authentication/data/services/api_service.dart";
import "package:dio/dio.dart";

class WasitAuthService {
  Future<void> login(String email, String password) async {
  try {
    final response = await ApiService.dio.post(
      "auth/login",
      data: {
        "email": email,
        "password": password,
      },
    );

    final data = response.data["data"];

    final accessToken = data["accessToken"]?.toString();
    final refreshToken = data["refreshToken"]?.toString();

    if (accessToken == null ||
        accessToken.isEmpty ||
        refreshToken == null ||
        refreshToken.isEmpty) {
      throw Exception("Wasit tokens were not returned");
    }

    await ApiService.saveTokens(accessToken, refreshToken);
  } on DioException catch (e) {
    log("Wasit Login Status: ${e.response?.statusCode}");
    log("Wasit Login Message: ${e.response?.data}");
    rethrow;
  }
}
}