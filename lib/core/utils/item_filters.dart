
const itemCategories = [
  "All",
  "Smart",
  "Emergency",
  "Vehicles",
  "Pets",
  "Personal Accessories",
  "Bags",
  "Valuable items",
  "golds",
  "Medical Devices",
  "Books and Documents",
  "Tools",
  "Other",
];

bool itemMatchesCategory(Map<String, dynamic> item, String selectedCategory) {
  if (selectedCategory == "All") return true;

  final category = item["category"]?.toString().toLowerCase().trim() ?? "";
  final subCategory = item["subCategoryName"]?.toString().toLowerCase().trim() ?? "";
  final filter = selectedCategory.toLowerCase().trim();

  return category == filter || subCategory == filter;
}

bool itemMatchesSearch(Map<String, dynamic> item, String query) {
  final normalizedQuery = query.trim().toLowerCase();
  if (normalizedQuery.isEmpty) return true;

  return [
    "title",
    "category",
    "subCategoryName",
    "location",
    "description",
    "type",
  ].any(
    (key) =>
        item[key]?.toString().toLowerCase().contains(normalizedQuery) == true,
  );
}
