
class CategoryModel {
  final int id;
  final String name;
  final List<SubCategoryModel> subCategories;

  CategoryModel({
    required this.id,
    required this.name,
    required this.subCategories,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json["id"],
      name: json["name"],
      subCategories: (json["subCategories"] as List)
          .map((item) => SubCategoryModel.fromJson(item))
          .toList(),
    );
  }
}

class SubCategoryModel {
  final int id;
  final String name;
  final int categoryId;
  final String categoryName;

  SubCategoryModel({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.categoryName,
  });

  factory SubCategoryModel.fromJson(Map<String, dynamic> json) {
    return SubCategoryModel(
      id: json["id"],
      name: json["name"],
      categoryId: json["categoryId"],
      categoryName: json["categoryName"],
    );
  }
}