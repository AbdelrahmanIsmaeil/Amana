const itemCategories = [
  "All",
  "Electronics",
  "Keys",
  "Accessories",
  "Bags",
  "Documents",
  "Wallets",
  "Clothings",
];

bool itemMatchesCategory(Map<String, dynamic> item, String selectedCategory) {
  if (selectedCategory == "All") return true;

  final category = item["category"]?.toString().toLowerCase() ?? "";
  final filter = selectedCategory.toLowerCase();
  final normalizedFilter = switch (filter) {
    "clothings" => "clothing",
    "accessories" => "accessory",
    "wallets" => "wallet",
    "keys" => "key",
    "bags" => "bag",
    "documents" => "document",
    _ => filter,
  };

  return category.contains(filter) || category.contains(normalizedFilter);
}

bool itemMatchesSearch(Map<String, dynamic> item, String query) {
  final normalizedQuery = query.trim().toLowerCase();
  if (normalizedQuery.isEmpty) return true;

  return ["title", "category", "location", "description", "type"].any(
    (key) =>
        item[key]?.toString().toLowerCase().contains(normalizedQuery) == true,
  );
}
