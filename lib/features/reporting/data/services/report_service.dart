import "dart:developer";
import "dart:io";

import "package:dio/dio.dart";
import "package:amana/features/authentication/data/services/api_service.dart";

class ReportService {
  Future<void> createReport({
    required String title,
    required String description,
    required String type,
    required int subCategoryId,
    required DateTime date,
    required String location,
    File? image,
  }) async {
    final data = FormData.fromMap({
      "Title": title,
      "Description": description,
      "Type": type,
      "LocationName": location,
      "SubCategoryId": subCategoryId,
      "DateReported": date.toUtc().toIso8601String(),
    });
    if (image != null) {
      data.files.add(
        MapEntry(
          "Images",
          await MultipartFile.fromFile(image.path),
        ),
      );
    }
    final response = await ApiService.dio.post("Reports", data: data);
    log("Report Status: ${response.statusCode}");
    log("Report Response: ${response.data}");
  }
  Future<List<Map<String, dynamic>>> getLostReports() async {
  try {
    final response = await ApiService.dio.get("Reports");
    final List data = response.data["data"]["data"];

    final items = data.where((item) => item["type"] == "LostItem").map((item) {
      final images = item["images"] as List;
      final imageUrl = images.isNotEmpty
          ? "https://wasitkheir.runasp.net${images[0]["imageUrl"]}"
          : "";

      return {
        "id": item["id"],
        "title": item["title"] ?? "No title",
        "description": item["description"] ?? "",
        "type": "lost",
        "status": item["status"],
        "location": item["locationName"] ?? "Unknown location",
        "date": item["dateReported"] ?? item["createdAt"] ?? "No date",
        "category": item["categoryName"] ?? "",
        "subCategoryName": item["subCategoryName"] ?? "",
        "imageUrl": imageUrl,
      };
    }).toList();

    log("Lost Reports Loaded: ${items.length}");
    return List<Map<String, dynamic>>.from(items);
  } catch (e) {
    log("Get Lost Reports Error: $e");
    rethrow;
  }
}
Future<List<Map<String, dynamic>>> getFoundReports() async {
  try {
    final response = await ApiService.dio.get("Reports");
    final List data = response.data["data"]["data"];

    final items = data.where((item) => item["type"] == "FoundItem").map((item) {
      final images = item["images"] as List;
      final imageUrl = images.isNotEmpty
          ? "https://wasitkheir.runasp.net${images[0]["imageUrl"]}"
          : "";

      return {
        "id": item["id"],
        "title": item["title"] ?? "No title",
        "description": item["description"] ?? "",
        "type": "found",
        "status": item["status"],
        "location": item["locationName"] ?? "Unknown location",
        "date": item["dateReported"] ?? item["createdAt"] ?? "No date",
        "category": item["categoryName"] ?? "",
        "subCategoryName": item["subCategoryName"] ?? "",
        "imageUrl": imageUrl,
      };
    }).toList();

    log("Found Reports Loaded: ${items.length}");
    return List<Map<String, dynamic>>.from(items);
  } catch (e) {
    log("Get Found Reports Error: $e");
    rethrow;
  }
}


  Future<List<Map<String, dynamic>>> getMyReports() async {
    try {
      final userId = await ApiService.getCurrentUserId();

      if (userId == null) {
        throw Exception("Wasit user ID not found");
      }

      log("Current Wasit User ID: $userId");

      final response = await ApiService.dio.get("Reports");
      final List data = response.data["data"]["data"];

      final items = data.where((item) {
        return item["createdById"]?.toString() == userId;
      }).map((item) {
        final images = item["images"] is List ? item["images"] as List : [];
        final imageUrl = images.isNotEmpty
            ? "https://wasitkheir.runasp.net${images[0]["imageUrl"]}"
            : "";

        return {
          "id": item["id"],
          "title": item["title"] ?? "No title",
          "description": item["description"] ?? "",
          "type": item["type"] == "FoundItem" ? "found" : "lost",
          "status": item["status"],
          "location": item["locationName"] ?? "Unknown location",
          "date": item["dateReported"] ?? item["createdAt"] ?? "No date",
          "category": item["categoryName"] ?? "",
          "subCategoryName": item["subCategoryName"] ?? "",
          "subCategoryId": item["subCategoryId"],
          "imageUrl": imageUrl,
        };
      }).toList();

      log("My Reports Loaded: ${items.length}");
      return List<Map<String, dynamic>>.from(items);
    } catch (error) {
      log("Get My Reports Error: $error");
      rethrow;
    }
  }

Future<void> deleteReport(String id) async {
  try {
    final response = await ApiService.dio.delete("Reports/$id");
    log("Delete Status: ${response.statusCode}");
  } on DioException catch (error) {
    log("Delete Status: ${error.response?.statusCode}");
    log("Delete Message: ${error.response?.data}");
    rethrow;
  }
}
}