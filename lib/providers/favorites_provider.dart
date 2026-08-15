import 'package:flutter/foundation.dart';
import '../models/recipe.dart';
import '../services/favorites_service.dart';

class FavoritesProvider extends ChangeNotifier {
  final FavoritesStorageService _storageService;
  List<Recipe> _favorites = [];
  String _searchQuery = '';

  FavoritesProvider({required FavoritesStorageService storageService})
      : _storageService = storageService {
    loadFavorites();
  }

  List<Recipe> get favorites {
    if (_searchQuery.isEmpty) {
      return _favorites;
    }
    return _favorites
        .where((recipe) =>
            recipe.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            recipe.category.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            recipe.area.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();
  }

  int get favoritesCount => _favorites.length;
  String get searchQuery => _searchQuery;

  void loadFavorites() {
    _favorites = _storageService.getFavorites();
    notifyListeners();
  }

  bool isFavorite(String recipeId) {
    return _storageService.isFavorite(recipeId);
  }

  Future<bool> toggleFavorite(Recipe recipe) async {
    final newState = await _storageService.toggleFavorite(recipe);
    loadFavorites();
    return newState;
  }

  Future<void> removeFavorite(String recipeId) async {
    await _storageService.removeFavorite(recipeId);
    loadFavorites();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void clearSearch() {
    _searchQuery = '';
    notifyListeners();
  }
}
