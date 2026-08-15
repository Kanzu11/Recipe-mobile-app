class Ingredient {
  final String name;
  final String measure;

  const Ingredient({
    required this.name,
    required this.measure,
  });

  String get imageUrl =>
      'https://www.themealdb.com/images/ingredients/${Uri.encodeComponent(name)}-Small.png';

  Map<String, dynamic> toMap() => {
        'name': name,
        'measure': measure,
      };

  factory Ingredient.fromMap(Map<dynamic, dynamic> map) => Ingredient(
        name: map['name'] as String? ?? '',
        measure: map['measure'] as String? ?? '',
      );
}

class Recipe {
  final String id;
  final String name;
  final String category;
  final String area;
  final String instructions;
  final String thumbnail;
  final List<String> tags;
  final String? youtubeUrl;
  final String? sourceUrl;
  final List<Ingredient> ingredients;

  const Recipe({
    required this.id,
    required this.name,
    this.category = '',
    this.area = '',
    this.instructions = '',
    required this.thumbnail,
    this.tags = const [],
    this.youtubeUrl,
    this.sourceUrl,
    this.ingredients = const [],
  });

  factory Recipe.fromJson(Map<String, dynamic> json) {
    // Extract ingredients & measures (TheMealDB provides 1 to 20)
    final ingredientsList = <Ingredient>[];
    for (var i = 1; i <= 20; i++) {
      final ingredient = json['strIngredient$i'];
      final measure = json['strMeasure$i'];

      if (ingredient != null &&
          ingredient is String &&
          ingredient.trim().isNotEmpty) {
        ingredientsList.add(
          Ingredient(
            name: ingredient.trim(),
            measure: (measure is String && measure.trim().isNotEmpty)
                ? measure.trim()
                : '',
          ),
        );
      }
    }

    // Extract tags
    List<String> tagsList = [];
    if (json['strTags'] != null && json['strTags'] is String) {
      final rawTags = (json['strTags'] as String).split(',');
      tagsList = rawTags
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
    }

    return Recipe(
      id: json['idMeal']?.toString() ?? '',
      name: json['strMeal']?.toString() ?? '',
      category: json['strCategory']?.toString() ?? '',
      area: json['strArea']?.toString() ?? '',
      instructions: json['strInstructions']?.toString() ?? '',
      thumbnail: json['strMealThumb']?.toString() ?? '',
      tags: tagsList,
      youtubeUrl: json['strYoutube']?.toString(),
      sourceUrl: json['strSource']?.toString(),
      ingredients: ingredientsList,
    );
  }

  // Convert to Map for Hive local storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'area': area,
      'instructions': instructions,
      'thumbnail': thumbnail,
      'tags': tags,
      'youtubeUrl': youtubeUrl,
      'sourceUrl': sourceUrl,
      'ingredients': ingredients.map((i) => i.toMap()).toList(),
    };
  }

  // Create Recipe from Map stored in Hive
  factory Recipe.fromMap(Map<dynamic, dynamic> map) {
    final rawIngredients = map['ingredients'] as List<dynamic>? ?? [];
    final ingredientsList = rawIngredients
        .map((item) => Ingredient.fromMap(Map<dynamic, dynamic>.from(item as Map)))
        .toList();

    final rawTags = map['tags'] as List<dynamic>? ?? [];
    final tagsList = rawTags.map((e) => e.toString()).toList();

    return Recipe(
      id: map['id']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      category: map['category']?.toString() ?? '',
      area: map['area']?.toString() ?? '',
      instructions: map['instructions']?.toString() ?? '',
      thumbnail: map['thumbnail']?.toString() ?? '',
      tags: tagsList,
      youtubeUrl: map['youtubeUrl']?.toString(),
      sourceUrl: map['sourceUrl']?.toString(),
      ingredients: ingredientsList,
    );
  }

  // Quick helper to format cooking steps
  List<String> get instructionSteps {
    if (instructions.trim().isEmpty) return [];
    return instructions
        .split(RegExp(r'\r?\n+'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty && s.length > 3)
        .toList();
  }
}
