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
    try {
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

      log("Request Data: ${data.fields}");

      final response = await ApiService.dio.post(
        "Reports",
        data: data,
      );

      log("Status: ${response.statusCode}");
      log("Response: ${response.data}");

    } on DioException catch (e) {
      log("ERROR STATUS: ${e.response?.statusCode}");
      log("ERROR DATA: ${e.response?.data}");
      log("ERROR MESSAGE: ${e.message}");
    }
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
        "createdById": item["createdById"],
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
          final images = item["images"] is List ? item["images"] as List : [];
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
            "createdById": item["createdById"],
          };
        }).toList();
        if (items.isNotEmpty) {
          log("Found Report ID: ${items.first["id"]}");
          log("Found Report Owner: ${items.first["createdById"]}");
        }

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
          "imageIds": images
          .where((image) => image["id"] != null)
          .map((image) => int.tryParse(image["id"].toString()))
          .whereType<int>()
          .toList(),
          "createdById": item["createdById"],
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

Future<void> updateReport({
  required int id,
  required String title,
  required String description,
  required String type,
  required int subCategoryId,
  required DateTime date,
  required String location,
  List<int> imageIdsToRemove = const [],
  File? image,
}) async {
  try {
    final data = FormData.fromMap({
      "Title": title,
      "Description": description,
      "Type": type,
      "LocationName": location,
      "SubCategoryId": subCategoryId,
      "DateReported": date.toUtc().toIso8601String(),
    });

    for (final imageId in imageIdsToRemove) {
      data.fields.add(
        MapEntry("ImageIdsToRemove", imageId.toString()),
      );
    }

    if (image != null) {
      data.files.add(
        MapEntry(
          "NewImages",
          await MultipartFile.fromFile(image.path),
        ),
      );
    }

    final response = await ApiService.dio.put(
      "Reports/$id",
      data: data,
    );

    log("Update Report Status: ${response.statusCode}");
    log("Update Report Response: ${response.data}");
  } on DioException catch (error) {
    log("Update Report Status: ${error.response?.statusCode}");
    log("Update Report Error: ${error.response?.data}");
    rethrow;
  }
}
}