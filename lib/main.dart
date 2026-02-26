import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_performance/firebase_performance.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/router/app_router.dart';
import 'core/services/messaging_service.dart';
import 'core/services/notification_scheduler.dart';
import 'core/services/native_widget_service.dart';
import 'core/theme/app_theme.dart';
import 'firebase_options.dart';

/// Top-level background message handler — required by Firebase.
/// Must be a top-level function (not a class method) so the
/// isolate can find it when the app is killed.
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  if (kDebugMode) {
    debugPrint(
      '📩 BG message: ${message.messageId} — ${message.notification?.title}',
    );
  }
}

void main() async {
  runZonedGuarded<Future<void>>(
    () async {
      WidgetsFlutterBinding.ensureInitialized();

      // Lock portrait orientation
      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ]);

      // Status bar style
      SystemChrome.setSystemUIOverlayStyle(
        const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          systemNavigationBarColor: Colors.transparent,
        ),
      );

      // Initialize Firebase
      try {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );

        try {
          await FirebaseAppCheck.instance.activate(
            androidProvider:
                kDebugMode
                    ? AndroidProvider.debug
                    : AndroidProvider.playIntegrity,
            appleProvider:
                kDebugMode
                    ? AppleProvider.debug
                    : AppleProvider.appAttestWithDeviceCheckFallback,
          );
          if (kDebugMode) debugPrint('✅ Firebase App Check initialized');
        } catch (e) {
          if (kDebugMode) debugPrint('⚠️ Firebase App Check init failed: $e');
        }

        await FirebaseAuth.instance.setSettings(
          forceRecaptchaFlow: false,
        );
        if (kDebugMode) debugPrint('✅ Firebase initialized OK');
      } catch (e) {
        if (kDebugMode) debugPrint('❌ Firebase init failed: $e');
      }

      // ── Crashlytics ──
      // Disable in debug to keep console clean; enable in release
      try {
        await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(
          !kDebugMode,
        );
        // Catch all Flutter framework errors
        FlutterError.onError =
            FirebaseCrashlytics.instance.recordFlutterFatalError;
      } catch (e) {
        if (kDebugMode) debugPrint('⚠️ Crashlytics init failed: $e');
      }

      // ── Performance Monitoring ──
      // Disable in debug to reduce noise; auto-collects in release
      try {
        await FirebasePerformance.instance.setPerformanceCollectionEnabled(
          !kDebugMode,
        );
      } catch (e) {
        if (kDebugMode) debugPrint('⚠️ Performance init failed: $e');
      }

      // Register background message handler BEFORE runApp
      try {
        FirebaseMessaging.onBackgroundMessage(
          _firebaseMessagingBackgroundHandler,
        );
      } catch (e) {
        if (kDebugMode) debugPrint('⚠️ Messaging init failed: $e');
      }

      // NOTE: Messaging/notification/icon init moved to DidyaApp._initServices()
      // to prevent crash when permission dialog appears before widget tree exists.

      runApp(const ProviderScope(child: DidyaApp()));
    },
    (error, stack) {
      // Catch all non-Flutter async errors
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    },
  );
}

class DidyaApp extends StatefulWidget {
  const DidyaApp({super.key});

  @override
  State<DidyaApp> createState() => _DidyaAppState();
}

class _DidyaAppState extends State<DidyaApp> with WidgetsBindingObserver {
  bool _hasCheckedIcon = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Initialize services AFTER widget tree is built
    _initServices();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Switch seasonal icon when app goes to BACKGROUND
    // This way if Android kills the process, user won't notice
    if (state == AppLifecycleState.paused && !_hasCheckedIcon) {
      _hasCheckedIcon = true; // Only once per session
      NativeWidgetService.checkAndApplySeasonalIcon().catchError((e) {
        if (kDebugMode) {
          debugPrint('⚠️ SeasonalIcon check failed (non-fatal): $e');
        }
      });
    }
  }

  Future<void> _initServices() async {
    // Small delay to ensure widget tree is fully rendered
    await Future.delayed(const Duration(milliseconds: 500));

    if (kDebugMode) debugPrint('🔧 [INIT] Starting service initialization...');

    try {
      if (kDebugMode) debugPrint('🔧 [INIT] MessagingService starting...');
      final messagingService = MessagingService();
      await messagingService.initialize();
      if (kDebugMode) debugPrint('🔧 [INIT] MessagingService done ✅');
    } catch (e) {
      if (kDebugMode) {
        debugPrint('⚠️ MessagingService init failed (non-fatal): $e');
      }
    }

    try {
      if (kDebugMode) debugPrint('🔧 [INIT] NotificationScheduler starting...');
      final notificationScheduler = NotificationScheduler();
      await notificationScheduler.initialize();
      if (kDebugMode) debugPrint('🔧 [INIT] NotificationScheduler done ✅');
    } catch (e) {
      if (kDebugMode) {
        debugPrint('⚠️ NotificationScheduler init failed (non-fatal): $e');
      }
    }

    if (kDebugMode) debugPrint('🔧 [INIT] All services initialized ✅');
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Didya',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      routerConfig: AppRouter.router,
    );
  }
}
