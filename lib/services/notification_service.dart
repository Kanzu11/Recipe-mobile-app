import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

/// Top-level background message handler required by FirebaseMessaging.
/// Must be annotated with @pragma('vm:entry-point') so it isn't tree-shaken.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Ensure Firebase is initialized for background processing if needed
  try {
    await Firebase.initializeApp();
  } catch (_) {}
  debugPrint('FCM Background Message received: ${message.messageId} - ${message.notification?.title}');
}

/// Service handling Firebase Cloud Messaging (Push Notifications).
class NotificationService {
  final FirebaseMessaging? _messaging;
  final bool isConfigured;

  String? _fcmToken;
  String? get fcmToken => _fcmToken;

  final StreamController<RemoteMessage> _foregroundMessageController =
      StreamController<RemoteMessage>.broadcast();

  /// Stream of foreground messages that screens can listen to.
  Stream<RemoteMessage> get onForegroundMessage => _foregroundMessageController.stream;

  NotificationService({FirebaseMessaging? messaging, this.isConfigured = true})
      : _messaging = isConfigured ? (messaging ?? FirebaseMessaging.instance) : null;

  /// Initialize FCM listeners and request notification permissions
  Future<void> initialize({
    Function(RemoteMessage message)? onNotificationTap,
  }) async {
    if (!isConfigured || _messaging == null) {
      debugPrint('NotificationService: Firebase not configured. Skipping FCM initialization.');
      return;
    }

    try {
      // 1. Request notification permissions (vital for iOS and Android 13+)
      final settings = await _messaging.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );

      debugPrint('FCM Authorization status: ${settings.authorizationStatus}');

      // 2. Fetch device FCM Token
      // ignore: deprecated_member_use
      _fcmToken = await _messaging.getToken();
      debugPrint('=============================================');
      debugPrint('📲 FCM DEVICE TOKEN (Use this for Firebase test notifications):');
      debugPrint(_fcmToken ?? 'Failed to get FCM Token');
      debugPrint('=============================================');

      // Listen for token refresh
      // ignore: deprecated_member_use
      _messaging.onTokenRefresh.listen((newToken) {
        _fcmToken = newToken;
        debugPrint('FCM Token refreshed: $newToken');
      });

      // 3. Foreground message listener
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        debugPrint('FCM Foreground message received: ${message.notification?.title}');
        _foregroundMessageController.add(message);
      });

      // 4. Message clicked when app is running in background
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        debugPrint('FCM Notification clicked (background): ${message.data}');
        if (onNotificationTap != null) {
          onNotificationTap(message);
        }
      });

      // 5. Initial message when app opened from terminated state
      final initialMessage = await _messaging.getInitialMessage();
      if (initialMessage != null) {
        debugPrint('FCM Notification launched app from terminated: ${initialMessage.data}');
        if (onNotificationTap != null) {
          onNotificationTap(initialMessage);
        }
      }
    } catch (e) {
      debugPrint('NotificationService initialization failed: $e');
    }
  }

  /// Subscribe to a topic (e.g. 'all_users', 'daily_recipes')
  Future<void> subscribeToTopic(String topic) async {
    if (_messaging != null) {
      await _messaging.subscribeToTopic(topic);
    }
  }

  /// Unsubscribe from a topic
  Future<void> unsubscribeFromTopic(String topic) async {
    if (_messaging != null) {
      await _messaging.unsubscribeFromTopic(topic);
    }
  }

  void dispose() {
    _foregroundMessageController.close();
  }
}
