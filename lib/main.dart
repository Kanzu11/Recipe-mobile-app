import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/favorites_provider.dart';
import 'providers/recipe_provider.dart';
import 'router/app_router.dart';
import 'services/api_service.dart';
import 'services/auth_service.dart';
import 'services/favorites_service.dart';
import 'services/notification_service.dart';
import 'theme/app_theme.dart';

final GlobalKey<ScaffoldMessengerState> rootScaffoldMessengerKey =
    GlobalKey<ScaffoldMessengerState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive favorites storage
  final favoritesStorageService = FavoritesStorageService();
  await favoritesStorageService.init();

  // Initialize Dio API service
  final apiService = RecipeApiService();

  // Initialize Firebase safely (gracefully handles cases before google-services.json is added)
  bool isFirebaseConfigured = false;
  try {
    await Firebase.initializeApp();
    isFirebaseConfigured = true;
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  } catch (e) {
    debugPrint('Firebase initialization note: $e');
  }

  // Initialize Notification Service
  final notificationService = NotificationService(isConfigured: isFirebaseConfigured);
  if (isFirebaseConfigured) {
    await notificationService.initialize();
  }

  // Initialize Auth Service
  final authService = AuthService(isConfigured: isFirebaseConfigured);

  final router = AppRouter.createRouter(notificationService);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<FavoritesProvider>(
          create: (_) => FavoritesProvider(storageService: favoritesStorageService),
        ),
        ChangeNotifierProvider<RecipeProvider>(
          create: (_) => RecipeProvider(apiService: apiService),
        ),
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider(authService: authService),
        ),
      ],
      child: RecipeApp(
        router: router,
        notificationService: notificationService,
      ),
    ),
  );
}

class RecipeApp extends StatefulWidget {
  final dynamic router;
  final NotificationService notificationService;

  const RecipeApp({
    super.key,
    required this.router,
    required this.notificationService,
  });

  @override
  State<RecipeApp> createState() => _RecipeAppState();
}

class _RecipeAppState extends State<RecipeApp> {
  @override
  void initState() {
    super.initState();
    // Listen to foreground notifications and display a sleek snackbar/banner
    widget.notificationService.onForegroundMessage.listen((RemoteMessage message) {
      final title = message.notification?.title ?? 'New Notification';
      final body = message.notification?.body ?? '';

      rootScaffoldMessengerKey.currentState?.showSnackBar(
        SnackBar(
          backgroundColor: AppTheme.secondary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          content: Row(
            children: [
              const Icon(Icons.notifications_active, color: Colors.white, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    if (body.isNotEmpty)
                      Text(
                        body,
                        style: const TextStyle(fontSize: 12),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
            ],
          ),
          duration: const Duration(seconds: 4),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      scaffoldMessengerKey: rootScaffoldMessengerKey,
      title: 'Recipe App 🍔',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: widget.router,
    );
  }
}
