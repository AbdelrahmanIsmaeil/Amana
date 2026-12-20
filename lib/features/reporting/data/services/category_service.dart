import 'dart:developer';

import 'package:amana/features/authentication/data/services/api_service.dart';
import 'package:amana/features/reporting/data/models/category_model.dart';

class CategoryService {
  Future<List<CategoryModel>> getCategories() async {
    try {
      final response = await ApiService.dio.get("Categories/tree");

      log("Categories Status: ${response.statusCode}");
      log("Categories Response: ${response.data}");

      final List data = response.data["data"];
      return data.map((item) => CategoryModel.fromJson(item)).toList();
    } catch (e) {
      log("Categories Error: $e");
      rethrow;
    }
  }
}