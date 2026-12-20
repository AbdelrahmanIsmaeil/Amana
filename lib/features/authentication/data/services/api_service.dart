
import "dart:convert";
import "dart:developer";

import "package:dio/dio.dart";
import "package:flutter_secure_storage/flutter_secure_storage.dart";

class ApiService {
  static const FlutterSecureStorage storage = FlutterSecureStorage();

  static final Dio dio = Dio(
    BaseOptions(
      baseUrl: "https://wasitkheir.runasp.net/api/",
      headers: {
        "Accept": "application/json",
      },
    ),
  );

  static final Dio refreshDio = Dio();

  static bool isSetup = false;
  static Future<String?>? refreshing;

  static Future<void> saveTokens(
    String accessToken,
    String refreshToken,
  ) async {
    await storage.write(key: "accessToken", value: accessToken);
    await storage.write(key: "refreshToken", value: refreshToken);
  }

  static Future<String?> getToken() async {
    return await storage.read(key: "accessToken");
  }
  static Future<String?> getCurrentUserId() async {
    try {
      final token = await getToken();

      if (token == null || token.isEmpty) return null;

      final parts = token.split(".");
      if (parts.length != 3) return null;

      final payload = jsonDecode(
        utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
      );

      if (payload is! Map) return null;

      final userId = payload[
        "http://schemas.xmlsoap.org/ws/2005/05/identity/claims/nameidentifier"
      ] ?? payload["sub"];

      return userId?.toString();
    } catch (error) {
      log("Get Wasit User ID Failed: $error");
      return null;
    }
  }

  static Future<void> deleteTokens() async {
    await storage.delete(key: "accessToken");
    await storage.delete(key: "refreshToken");
  }

  static Future<String?> refreshAccessToken() {
    if (refreshing != null) return refreshing!;

    refreshing = _refreshToken();

    return refreshing!.whenComplete(() {
      refreshing = null;
    });
  }

  static Future<String?> _refreshToken() async {
    try {
      final refreshToken = await storage.read(key: "refreshToken");

      if (refreshToken == null || refreshToken.isEmpty) {
        await deleteTokens();
        return null;
      }

      final response = await refreshDio.post(
        "https://wasitkheir.runasp.net/api/auth/refresh-token",
        data: {
          "refreshToken": refreshToken,
        },
      );

      final responseData = response.data;

      if (responseData is! Map) {
        await deleteTokens();
        return null;
      }

      final data = responseData["data"];

      if (data is! Map) {
        await deleteTokens();
        return null;
      }

      final accessToken = data["accessToken"]?.toString();
      final newRefreshToken = data["refreshToken"]?.toString();

      if (accessToken == null ||
          accessToken.isEmpty ||
          newRefreshToken == null ||
          newRefreshToken.isEmpty) {
        await deleteTokens();
        return null;
      }

      await saveTokens(accessToken, newRefreshToken);

      log("Wasit Token Refreshed");

      return accessToken;
    } catch (error) {
      log("Token Refresh Failed");
      await deleteTokens();
      return null;
    }
  }

    static bool isAuthEndpoint(String path) {
      final url = path.toLowerCase();

      return url.contains("auth/login") ||
          url.contains("auth/signup") ||
          url.contains("auth/refresh-token");
    }

  static Future<void> setupToken() async {
    if (isSetup) return;

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          if (isAuthEndpoint(options.path)) {
            handler.next(options);
            return;
          }

          final token = await getToken();

          if (token != null && token.isNotEmpty) {
            options.headers["Authorization"] = "Bearer $token";
          }

          handler.next(options);
        },
        onError: (error, handler) async {
          final options = error.requestOptions;

          if (error.response?.statusCode != 401 ||
              options.extra["retried"] == true ||
              isAuthEndpoint(options.path)) {
            handler.next(error);
            return;
          }

          final newToken = await refreshAccessToken();

          if (newToken == null) {
            handler.next(error);
            return;
          }

          options.headers["Authorization"] = "Bearer $newToken";
          options.extra["retried"] = true;

          try {
            final response = await dio.fetch(options);
            handler.resolve(response);
          } catch (e) {
            handler.reject(
              e is DioException
                  ? e
                  : DioException(
                      requestOptions: options,
                      error: e,
                    ),
            );
          }
        },
      ),
    );

    isSetup = true;
  }

  static Future<void> checkToken() async {
    final token = await getToken();

    log(
      token == null || token.isEmpty
          ? "Wasit Token: NOT FOUND"
          : "Wasit Token: FOUND",
    );
  }
}