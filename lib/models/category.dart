/// One meal category from TheMealDB, for example "Seafood" or "Dessert".
class Category {
  final String id;
  final String name;
  final String thumbnail; // image URL
  final String description;

  const Category({
    required this.id,
    required this.name,
    required this.thumbnail,
    required this.description,
  });

  /// Turns one JSON object from /categories.php into a [Category].
  ///
  /// Example JSON:
  /// {"idCategory": "1", "strCategory": "Beef",
  ///  "strCategoryThumb": "https://...", "strCategoryDescription": "..."}
  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['idCategory']?.toString() ?? '',
      name: json['strCategory'] ?? 'Unknown',
      thumbnail: json['strCategoryThumb'] ?? '',
      description: json['strCategoryDescription'] ?? '',
    );
  }
}
