import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/favorites_provider.dart';
import 'providers/recipe_provider.dart';
import 'router/app_router.dart';
import 'services/api_service.dart';
import 'services/favorites_service.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive favorites storage
  final favoritesStorageService = FavoritesStorageService();
  await favoritesStorageService.init();

  // Initialize Dio API service
  final apiService = RecipeApiService();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<FavoritesProvider>(
          create: (_) => FavoritesProvider(storageService: favoritesStorageService),
        ),
        ChangeNotifierProvider<RecipeProvider>(
          create: (_) => RecipeProvider(apiService: apiService),
        ),
      ],
      child: const RecipeApp(),
    ),
  );
}

class RecipeApp extends StatelessWidget {
  const RecipeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Recipe App 🍔',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: AppRouter.router,
    );
  }
}
