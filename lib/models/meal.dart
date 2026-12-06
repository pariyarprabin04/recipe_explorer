/// One ingredient of a meal, with its measure (for example "2 tbsp" + "Sugar").
class Ingredient {
  final String name;
  final String measure;

  const Ingredient({required this.name, required this.measure});

  /// TheMealDB has a small picture for every ingredient.
  String get imageUrl =>
      'https://www.themealdb.com/images/ingredients/${Uri.encodeComponent(name)}-small.png';
}

/// One meal (recipe) from TheMealDB.
///
/// Some endpoints return only a few fields. filter.php returns just the
/// id, name and picture, so the other fields can be null or empty.
/// lookup.php and search.php return everything.
class Meal {
  final String id;
  final String name;
  final String thumbnail; // image URL
  final String? category;
  final String? area; // country / cuisine, e.g. "Italian"
  final String? instructions;
  final String? youtubeUrl;
  final List<Ingredient> ingredients;

  const Meal({
    required this.id,
    required this.name,
    required this.thumbnail,
    this.category,
    this.area,
    this.instructions,
    this.youtubeUrl,
    this.ingredients = const [],
  });

  /// Turns one JSON object from TheMealDB into a [Meal].
  factory Meal.fromJson(Map<String, dynamic> json) {
    // TheMealDB does not send ingredients as a list. It sends 20 separate
    // fields: strIngredient1 ... strIngredient20, and strMeasure1 ...
    // strMeasure20. Unused fields are "" or null, so we skip those.
    final List<Ingredient> ingredients = [];
    for (int i = 1; i <= 20; i++) {
      final String? name = _clean(json['strIngredient$i']);
      final String? measure = _clean(json['strMeasure$i']);
      if (name != null) {
        ingredients.add(Ingredient(name: name, measure: measure ?? ''));
      }
    }

    return Meal(
      id: json['idMeal']?.toString() ?? '',
      name: _clean(json['strMeal']) ?? 'Untitled recipe',
      thumbnail: _clean(json['strMealThumb']) ?? '',
      category: _clean(json['strCategory']),
      area: _clean(json['strArea']),
      instructions: _clean(json['strInstructions']),
      youtubeUrl: _clean(json['strYoutube']),
      ingredients: ingredients,
    );
  }

  /// Turns the meal back into JSON so it can be saved as a favorite.
  /// We use the same keys as TheMealDB, so [Meal.fromJson] can read it back.
  Map<String, dynamic> toJson() {
    return {
      'idMeal': id,
      'strMeal': name,
      'strMealThumb': thumbnail,
      'strCategory': category,
      'strArea': area,
    };
  }

  /// A smaller version of the picture, for lists (loads faster).
  String get smallThumbnail =>
      thumbnail.isEmpty ? '' : '$thumbnail/medium';

  /// Splits the instructions into separate steps for a nicer layout.
  List<String> get steps {
    if (instructions == null) return [];
    return instructions!
        .split(RegExp(r'[\r\n]+'))
        .map((line) => line.trim())
        // Remove lines like "STEP 1" or "1." that only number the steps.
        .where((line) =>
            line.isNotEmpty &&
            !RegExp(r'^(step\s*)?\d+[.:)]?$', caseSensitive: false)
                .hasMatch(line))
        .toList();
  }

  /// Returns the text without extra spaces, or null if it is empty.
  static String? _clean(dynamic value) {
    if (value == null) return null;
    final String text = value.toString().trim();
    return text.isEmpty ? null : text;
  }
}
