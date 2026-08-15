import 'dart:developer';
import 'package:dio/dio.dart';
import '../models/category.dart';
import '../models/recipe.dart';

class RecipeApiService {
  final Dio _dio;

  RecipeApiService({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: 'https://www.themealdb.com/api/json/v1/1',
                connectTimeout: const Duration(seconds: 10),
                receiveTimeout: const Duration(seconds: 10),
                headers: {
                  'Accept': 'application/json',
                },
              ),
            );

  // Fetch all meal categories
  Future<List<RecipeCategory>> getCategories() async {
    try {
      final response = await _dio.get('/categories.php');
      if (response.statusCode == 200 && response.data != null) {
        final dynamic data = response.data;
        final List categoriesJson = data['categories'] as List? ?? [];
        return categoriesJson
            .map((json) => RecipeCategory.fromJson(json as Map<String, dynamic>))
            .toList();
      }
      return _fallbackCategories;
    } catch (e) {
      log('Error fetching categories: $e');
      return _fallbackCategories;
    }
  }

  // Search meals by name
  Future<List<Recipe>> searchMeals(String query) async {
    try {
      final response = await _dio.get(
        '/search.php',
        queryParameters: {'s': query.trim()},
      );
      if (response.statusCode == 200 && response.data != null) {
        final dynamic data = response.data;
        final List? mealsJson = data['meals'] as List?;
        if (mealsJson == null) return [];
        return mealsJson
            .map((json) => Recipe.fromJson(json as Map<String, dynamic>))
            .toList();
      }
      return [];
    } catch (e) {
      log('Error searching meals: $e');
      return _fallbackRecipes
          .where((r) => r.name.toLowerCase().contains(query.toLowerCase()))
          .toList();
    }
  }

  // Filter meals by Category (e.g. Seafood, Chicken, Pasta)
  Future<List<Recipe>> getMealsByCategory(String category) async {
    try {
      final response = await _dio.get(
        '/filter.php',
        queryParameters: {'c': category},
      );
      if (response.statusCode == 200 && response.data != null) {
        final dynamic data = response.data;
        final List? mealsJson = data['meals'] as List?;
        if (mealsJson == null) return [];
        return mealsJson
            .map((json) => Recipe(
                  id: json['idMeal']?.toString() ?? '',
                  name: json['strMeal']?.toString() ?? '',
                  thumbnail: json['strMealThumb']?.toString() ?? '',
                  category: category,
                ))
            .toList();
      }
      return _fallbackRecipes
          .where((r) => r.category.toLowerCase() == category.toLowerCase())
          .toList();
    } catch (e) {
      log('Error filtering meals by category: $e');
      return _fallbackRecipes
          .where((r) => r.category.toLowerCase() == category.toLowerCase())
          .toList();
    }
  }

  // Get full meal details by ID
  Future<Recipe?> getMealDetails(String id) async {
    try {
      final response = await _dio.get(
        '/lookup.php',
        queryParameters: {'i': id},
      );
      if (response.statusCode == 200 && response.data != null) {
        final dynamic data = response.data;
        final List? mealsJson = data['meals'] as List?;
        if (mealsJson != null && mealsJson.isNotEmpty) {
          return Recipe.fromJson(mealsJson.first as Map<String, dynamic>);
        }
      }
      return _fallbackRecipes.firstWhere(
        (r) => r.id == id,
        orElse: () => _fallbackRecipes.first,
      );
    } catch (e) {
      log('Error getting meal details: $e');
      return _fallbackRecipes.firstWhere(
        (r) => r.id == id,
        orElse: () => _fallbackRecipes.first,
      );
    }
  }

  // Get a random meal
  Future<Recipe?> getRandomMeal() async {
    try {
      final response = await _dio.get('/random.php');
      if (response.statusCode == 200 && response.data != null) {
        final dynamic data = response.data;
        final List? mealsJson = data['meals'] as List?;
        if (mealsJson != null && mealsJson.isNotEmpty) {
          return Recipe.fromJson(mealsJson.first as Map<String, dynamic>);
        }
      }
      return _fallbackRecipes.first;
    } catch (e) {
      log('Error getting random meal: $e');
      return _fallbackRecipes.first;
    }
  }

  // Fallback data for offline mode / connectivity issues
  static final List<RecipeCategory> _fallbackCategories = [
    const RecipeCategory(
      id: '1',
      name: 'Beef',
      thumbnail: 'https://www.themealdb.com/images/category/beef.png',
      description: 'Savory beef recipes, steaks, burgers and stews.',
    ),
    const RecipeCategory(
      id: '2',
      name: 'Chicken',
      thumbnail: 'https://www.themealdb.com/images/category/chicken.png',
      description: 'Delicious chicken dishes from around the world.',
    ),
    const RecipeCategory(
      id: '3',
      name: 'Dessert',
      thumbnail: 'https://www.themealdb.com/images/category/dessert.png',
      description: 'Sweet treats, cakes, cookies and pastries.',
    ),
    const RecipeCategory(
      id: '4',
      name: 'Pasta',
      thumbnail: 'https://www.themealdb.com/images/category/pasta.png',
      description: 'Classic Italian pasta, sauces, and noodles.',
    ),
    const RecipeCategory(
      id: '5',
      name: 'Seafood',
      thumbnail: 'https://www.themealdb.com/images/category/seafood.png',
      description: 'Fresh fish, shrimp, salmon and seafood delights.',
    ),
    const RecipeCategory(
      id: '6',
      name: 'Vegetarian',
      thumbnail: 'https://www.themealdb.com/images/category/vegetarian.png',
      description: 'Wholesome meat-free dishes full of vibrant flavor.',
    ),
  ];

  static final List<Recipe> _fallbackRecipes = [
    const Recipe(
      id: '52772',
      name: 'Teriyaki Chicken Casserole',
      category: 'Chicken',
      area: 'Japanese',
      instructions:
          'Preheat oven to 350° F. Spray a 9x13-inch baking dish with cooking spray.\n'
          'Combine soy sauce, water, brown sugar, ginger and garlic in a small saucepan over medium heat.\n'
          'Bring to a boil then reduce heat and simmer until thickened.\n'
          'Place chicken in the prepared baking dish and pour the sauce over top.\n'
          'Bake for 30 minutes until cooked through. Serve hot with steamed rice and broccoli.',
      thumbnail:
          'https://www.themealdb.com/images/media/meals/wvpsxx1468256321.jpg',
      tags: ['Meat', 'Casserole'],
      youtubeUrl: 'https://www.youtube.com/watch?v=4aZr5hZXP_s',
      ingredients: [
        Ingredient(name: 'Soy Sauce', measure: '3/4 cup'),
        Ingredient(name: 'Water', measure: '1/2 cup'),
        Ingredient(name: 'Brown Sugar', measure: '1/4 cup'),
        Ingredient(name: 'Ground Ginger', measure: '1/2 tsp'),
        Ingredient(name: 'Minced Garlic', measure: '1/2 tsp'),
        Ingredient(name: 'Chicken Breasts', measure: '2 lbs'),
      ],
    ),
    const Recipe(
      id: '52855',
      name: 'Classic Burger with Fries',
      category: 'Beef',
      area: 'American',
      instructions:
          'Season minced beef with salt, pepper, and garlic powder.\n'
          'Form into patties and grill on high heat for 4 minutes per side.\n'
          'Toast the brioche buns with melted butter.\n'
          'Assemble burger with lettuce, tomato slices, cheddar cheese, and signature sauce.',
      thumbnail:
          'https://www.themealdb.com/images/media/meals/k29viq1585565050.jpg',
      tags: ['Cheeseburger', 'FastFood'],
      ingredients: [
        Ingredient(name: 'Beef Mince', measure: '500g'),
        Ingredient(name: 'Brioche Buns', measure: '4'),
        Ingredient(name: 'Cheddar Cheese', measure: '4 slices'),
        Ingredient(name: 'Lettuce', measure: '1 head'),
        Ingredient(name: 'Tomato', measure: '2 sliced'),
      ],
    ),
  ];
}
