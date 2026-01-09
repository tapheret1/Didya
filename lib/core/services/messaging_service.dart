import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/router/app_router.dart';

/// Riverpod provider
final messagingServiceProvider = Provider<MessagingService>((ref) {
  return MessagingService();
});

/// Firebase Cloud Messaging Service
class MessagingService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  /// Initialize — request permission and setup handlers
  Future<void> initialize() async {
    try {
      // Request permission (iOS + Android 13+)
      final settings = await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );
      if (kDebugMode) {
        debugPrint('📱 FCM permission: ${settings.authorizationStatus}');
      }

      // Initialize local notifications for foreground display
      const androidSettings = AndroidInitializationSettings(
        '@mipmap/ic_launcher',
      );
      const initSettings = InitializationSettings(android: androidSettings);
      await _localNotifications.initialize(settings: initSettings);

      // Create notification channels for Android
      final androidPlugin =
          _localNotifications
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >();

      // Main notification channel
      await androidPlugin?.createNotificationChannel(
        const AndroidNotificationChannel(
          'didya_notifications',
          'Didya Notifications',
          description: 'Notifications from Didya',
          importance: Importance.high,
          playSound: true,
        ),
      );

      // Buzz channels (3 levels)
      await androidPlugin?.createNotificationChannel(
        const AndroidNotificationChannel(
          'didya_buzz_gentle',
          'Gentle Buzz',
          description: 'Gentle reminders',
          importance: Importance.defaultImportance,
          playSound: true,
        ),
      );
      await androidPlugin?.createNotificationChannel(
        const AndroidNotificationChannel(
          'didya_buzz',
          'Active Buzz',
          description: 'Active reminders',
          importance: Importance.high,
          playSound: true,
          enableVibration: true,
        ),
      );
      await androidPlugin?.createNotificationChannel(
        const AndroidNotificationChannel(
          'didya_buzz_urgent',
          'Urgent Buzz',
          description: 'Urgent reminders',
          importance: Importance.max,
          playSound: true,
          enableVibration: true,
        ),
      );

      // Handle foreground messages
      FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

      // Handle background/terminated tap
      FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageTap);

      // Check if app was opened from a notification
      final initialMessage = await _messaging.getInitialMessage();
      if (initialMessage != null) {
        _handleMessageTap(initialMessage);
      }

      // Save FCM token to user doc (if already logged in)
      await _saveTokenToFirestore();

      // Listen for token refresh
      _messaging.onTokenRefresh.listen((newToken) {
        _saveTokenToFirestore(token: newToken);
      });

      // Also save token when user signs in (since initialize() may run before login)
      FirebaseAuth.instance.authStateChanges().listen((user) {
        if (user != null) {
          if (kDebugMode) {
            debugPrint(
              '🔑 Auth state changed: user ${user.uid} — saving FCM token',
            );
          }
          _saveTokenToFirestore();
        }
      });

      if (kDebugMode) debugPrint('✅ MessagingService initialized');
    } catch (e) {
      if (kDebugMode) debugPrint('❌ MessagingService.initialize error: $e');
    }
  }

  /// Save FCM token to user's Firestore document
  Future<void> _saveTokenToFirestore({String? token}) async {
    try {
      final fcmToken = token ?? await _messaging.getToken();
      if (fcmToken == null) {
        if (kDebugMode) debugPrint('⚠️ FCM token is null, skipping save');
        return;
      }

      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId == null) {
        if (kDebugMode) {
          debugPrint('⚠️ No user logged in, skipping FCM token save');
        }
        return;
      }

      if (kDebugMode) {
        debugPrint(
          '📲 Saving FCM token for user $userId: ${fcmToken.substring(0, 20)}...',
        );
      }
      await FirebaseFirestore.instance.collection('users').doc(userId).set({
        'fcmToken': fcmToken,
      }, SetOptions(merge: true));
      if (kDebugMode) {
        debugPrint('✅ FCM token saved successfully for user $userId');
      }
    } catch (e) {
      if (kDebugMode) debugPrint('❌ Failed to save FCM token: $e');
    }
  }

  /// Get current FCM token
  Future<String?> getToken() async {
    try {
      return await _messaging.getToken();
    } catch (e) {
      if (kDebugMode) debugPrint('❌ MessagingService.getToken error: $e');
      return null;
    }
  }

  /// Delete token
  Future<void> deleteToken() async {
    try {
      await _messaging.deleteToken();
      if (kDebugMode) debugPrint('🗑️ FCM token deleted');
    } catch (e) {
      if (kDebugMode) debugPrint('❌ MessagingService.deleteToken error: $e');
    }
  }

  /// Subscribe to topic
  Future<void> subscribeToTopic(String topic) async {
    try {
      await _messaging.subscribeToTopic(topic);
      if (kDebugMode) debugPrint('📌 Subscribed to topic: $topic');
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ MessagingService.subscribeToTopic error: $e');
      }
    }
  }

  /// Unsubscribe from topic
  Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await _messaging.unsubscribeFromTopic(topic);
      if (kDebugMode) debugPrint('📌 Unsubscribed from topic: $topic');
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ MessagingService.unsubscribeFromTopic error: $e');
      }
    }
  }

  /// Listen for token refresh
  Stream<String> get onTokenRefresh => _messaging.onTokenRefresh;

  /// Handle foreground message — show local notification
  void _handleForegroundMessage(RemoteMessage message) {
    if (kDebugMode) {
      debugPrint('📩 Foreground message: ${message.notification?.title}');
    }
    final notification = message.notification;
    if (notification != null) {
      _localNotifications.show(
        id: notification.hashCode,
        title: notification.title ?? 'Didya',
        body: notification.body ?? '',
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'didya_notifications',
            'Didya Notifications',
            channelDescription: 'Thông báo từ Didya',
            importance: Importance.high,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
          ),
        ),
      );
    }
  }

  /// Handle message tap (background/terminated)
  void _handleMessageTap(RemoteMessage message) {
    if (kDebugMode) debugPrint('👆 Message tap: ${message.data}');

    // Small delay to ensure widget tree and router are ready
    Future.delayed(const Duration(milliseconds: 300), () {
      final data = message.data;
      final type = data['type'] as String? ?? '';
      final router = AppRouter.router;

      switch (type) {
        case 'task':
        case 'reminder':
          // Navigate to task cards (inbox)
          final taskId = data['taskId'] as String?;
          if (taskId != null) {
            router.push('/task-cards', extra: {'initialTaskId': taskId});
          } else {
            router.go('/home');
          }

        case 'buzz':
        case 'buzz_gentle':
        case 'buzz_urgent':
          // Navigate to notifications screen with buzz context
          final senderName = data['senderName'] as String? ?? '';
          final taskContent = data['taskContent'] as String? ?? '';
          router.push(
            '/notifications',
            extra: {'senderName': senderName, 'taskContent': taskContent},
          );

        case 'proof':
          // Navigate to view proof
          final taskId = data['taskId'] as String?;
          if (taskId != null) {
            router.push(
              '/view-proof',
              extra: {
                'recipientName': data['recipientName'] ?? '',
                'taskContent': data['taskContent'] ?? '',
                'proofPhotoUrl': data['proofPhotoUrl'] ?? '',
                'taskId': taskId,
              },
            );
          } else {
            router.go('/home');
          }

        case 'friend_request':
        case 'friend_accepted':
          router.push('/connect-friend');

        case 'streak':
          router.push('/streaks');

        default:
          // Fallback: go to home
          router.go('/home');
      }
    });
  }
}
