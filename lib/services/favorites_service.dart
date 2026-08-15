import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/recipe.dart';

class FavoritesStorageService {
  static const String boxName = 'favorite_recipes_box';
  Box? _box;

  Future<void> init() async {
    await Hive.initFlutter();
    _box = await Hive.openBox(boxName);
  }

  Box get box {
    if (_box == null || !_box!.isOpen) {
      throw StateError('Favorites box is not initialized. Call init() first.');
    }
    return _box!;
  }

  // Get all saved favorite recipes
  List<Recipe> getFavorites() {
    try {
      final values = box.values.toList();
      return values.map((item) {
        final map = Map<dynamic, dynamic>.from(item as Map);
        return Recipe.fromMap(map);
      }).toList();
    } catch (e) {
      debugPrint('Error loading favorites from Hive: $e');
      return [];
    }
  }

  // Check if a recipe is marked as favorite
  bool isFavorite(String recipeId) {
    return box.containsKey(recipeId);
  }

  // Add recipe to favorites
  Future<void> addFavorite(Recipe recipe) async {
    await box.put(recipe.id, recipe.toMap());
  }

  // Remove recipe from favorites
  Future<void> removeFavorite(String recipeId) async {
    await box.delete(recipeId);
  }

  // Toggle favorite status
  Future<bool> toggleFavorite(Recipe recipe) async {
    if (isFavorite(recipe.id)) {
      await removeFavorite(recipe.id);
      return false;
    } else {
      await addFavorite(recipe);
      return true;
    }
  }

  // ValueListenable for reactive Hive UI updates
  ValueListenable<Box> listenable() {
    return box.listenable();
  }
}
