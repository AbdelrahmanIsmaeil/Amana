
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

  String normalizeCategory(String value) {
    final normalized = value.toLowerCase().trim();
    return normalized.endsWith("s") && !normalized.endsWith("ss")
        ? normalized.substring(0, normalized.length - 1)
        : normalized;
  }

  final category = normalizeCategory(item["category"]?.toString() ?? "");
  final subCategory = normalizeCategory(
    item["subCategoryName"]?.toString() ?? "",
  );
  final filter = normalizeCategory(selectedCategory);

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
