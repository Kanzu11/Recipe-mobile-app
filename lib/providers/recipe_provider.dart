import 'package:flutter/foundation.dart';
import '../models/category.dart';
import '../models/recipe.dart';
import '../services/api_service.dart';

enum RecipeLoadingStatus { initial, loading, success, error }

class RecipeProvider extends ChangeNotifier {
  final RecipeApiService _apiService;

  RecipeProvider({required RecipeApiService apiService})
      : _apiService = apiService;

  List<RecipeCategory> _categories = [];
  String _selectedCategory = 'Beef';
  List<Recipe> _categoryRecipes = [];
  List<Recipe> _searchResults = [];
  Recipe? _featuredRecipe;
  final Map<String, Recipe> _recipeDetailsCache = {};

  RecipeLoadingStatus _status = RecipeLoadingStatus.initial;
  RecipeLoadingStatus _searchStatus = RecipeLoadingStatus.initial;
  String _errorMessage = '';
  String _searchQuery = '';

  List<RecipeCategory> get categories => _categories;
  String get selectedCategory => _selectedCategory;
  List<Recipe> get categoryRecipes => _categoryRecipes;
  List<Recipe> get searchResults => _searchResults;
  Recipe? get featuredRecipe => _featuredRecipe;
  RecipeLoadingStatus get status => _status;
  RecipeLoadingStatus get searchStatus => _searchStatus;
  String get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  bool get isSearching => _searchQuery.trim().isNotEmpty;

  // Initialize home screen data
  Future<void> loadInitialData() async {
    _status = RecipeLoadingStatus.loading;
    notifyListeners();

    try {
      // 1. Fetch categories
      _categories = await _apiService.getCategories();
      if (_categories.isNotEmpty) {
        _selectedCategory = _categories.first.name;
      }

      // 2. Fetch featured recipe
      _featuredRecipe = await _apiService.getRandomMeal();

      // 3. Fetch meals for the first category
      if (_selectedCategory.isNotEmpty) {
        _categoryRecipes = await _apiService.getMealsByCategory(_selectedCategory);
      }

      _status = RecipeLoadingStatus.success;
    } catch (e) {
      _errorMessage = 'Failed to load recipes. Please check your connection.';
      _status = RecipeLoadingStatus.error;
    }

    notifyListeners();
  }

  // Select another category
  Future<void> selectCategory(String categoryName) async {
    if (_selectedCategory == categoryName && _categoryRecipes.isNotEmpty) return;
    _selectedCategory = categoryName;
    _status = RecipeLoadingStatus.loading;
    notifyListeners();

    try {
      _categoryRecipes = await _apiService.getMealsByCategory(categoryName);
      _status = RecipeLoadingStatus.success;
    } catch (e) {
      _errorMessage = 'Could not load recipes for $categoryName.';
      _status = RecipeLoadingStatus.error;
    }

    notifyListeners();
  }

  // Search recipes
  Future<void> search(String query) async {
    _searchQuery = query;
    if (query.trim().isEmpty) {
      _searchResults = [];
      _searchStatus = RecipeLoadingStatus.initial;
      notifyListeners();
      return;
    }

    _searchStatus = RecipeLoadingStatus.loading;
    notifyListeners();

    try {
      _searchResults = await _apiService.searchMeals(query.trim());
      _searchStatus = RecipeLoadingStatus.success;
    } catch (e) {
      _errorMessage = 'Search failed.';
      _searchStatus = RecipeLoadingStatus.error;
    }

    notifyListeners();
  }

  void clearSearch() {
    _searchQuery = '';
    _searchResults = [];
    _searchStatus = RecipeLoadingStatus.initial;
    notifyListeners();
  }

  // Get full details for a recipe (cached or fetched)
  Future<Recipe?> getRecipeDetails(String id) async {
    if (_recipeDetailsCache.containsKey(id)) {
      return _recipeDetailsCache[id];
    }

    // Check if featured recipe is this one and already detailed
    if (_featuredRecipe != null &&
        _featuredRecipe!.id == id &&
        _featuredRecipe!.ingredients.isNotEmpty) {
      return _featuredRecipe;
    }

    try {
      final recipe = await _apiService.getMealDetails(id);
      if (recipe != null) {
        _recipeDetailsCache[id] = recipe;
      }
      return recipe;
    } catch (e) {
      return null;
    }
  }

  // Refresh data
  Future<void> refresh() async {
    await loadInitialData();
  }
}
