import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

// Auth screens
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/phone_input_screen.dart';
import '../../features/auth/presentation/screens/otp_screen.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/create_password_screen.dart';
import '../../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../../features/onboarding/presentation/screens/widget_guide_screen.dart';
import '../../features/onboarding/presentation/screens/permission_screen.dart';
import '../../features/onboarding/presentation/screens/widget_style_screen.dart';
import '../../features/onboarding/presentation/screens/onboarding_photo_proof_screen.dart';

// Premium
import '../../features/premium/presentation/screens/premium_screen.dart';
import '../../features/premium/presentation/screens/stats_screen.dart';

// Friend
import '../../features/friend/presentation/screens/friend_profile_screen.dart';

// Main screens
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/home/presentation/screens/home_urgent_screen.dart';
import '../../features/home/presentation/screens/empty_task_screen.dart';
import '../../features/reminder/presentation/screens/create_reminder_screen.dart';
import '../../features/reminder/presentation/screens/send_success_screen.dart';
import '../../features/reminder/presentation/screens/select_recipient_screen.dart';
import '../../features/reminder/presentation/screens/time_picker_screen.dart';
import '../../features/reminder/presentation/screens/confirm_send_screen.dart';
import '../../features/reminder/presentation/screens/message_composer_screen.dart';

import '../../features/camera/presentation/screens/camera_proof_screen.dart';
import '../../features/friend/presentation/screens/connect_friend_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/profile/presentation/screens/edit_profile_screen.dart';
import '../../features/history/presentation/screens/completion_history_screen.dart';
import '../../features/streaks/presentation/screens/streaks_screen.dart';
import '../../features/streaks/presentation/screens/unlock_gift_screen.dart';
import '../../features/notifications/presentation/screens/notifications_inbox_screen.dart';
import '../../features/notifications/presentation/screens/buzz_screen.dart';
import '../../features/notifications/presentation/screens/send_buzz_screen.dart';
import '../../features/notifications/presentation/screens/urgent_buzz_screen.dart';
import '../../features/task/presentation/screens/task_cards_screen.dart';
import '../../features/proof/presentation/screens/proof_success_screen.dart';
import '../../features/proof/presentation/screens/photo_review_screen.dart';
import '../../features/legal/privacy_policy_screen.dart';
import '../../features/legal/terms_of_service_screen.dart';
import '../../features/legal/licenses_screen.dart';
import '../../features/proof/presentation/screens/view_proof_screen.dart';
import '../../features/task/data/task_model.dart';
import '../../core/l10n/app_strings.dart';

/// Routes that do NOT require authentication
const _publicRoutes = [
  '/splash',
  '/login',
  '/phone',
  '/otp',
  '/create-password',
  '/forgot-password',
  '/onboarding',
  '/widget-guide',
  '/permission',
  '/widget-style',
  '/onboarding-photo-proof',
];

/// App Router - go_router configuration
abstract class AppRouter {
  static final GlobalKey<NavigatorState> rootNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'root');

  static final GoRouter router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/splash',
    debugLogDiagnostics: kDebugMode,
    // ── Security: redirect unauthenticated users to /login ──
    redirect: (context, state) {
      final user = FirebaseAuth.instance.currentUser;
      final path = state.uri.path;
      final isPublic = _publicRoutes.contains(path);

      // Check if fully registered (has email/password provider)
      final isFullyRegistered =
          user != null &&
          user.providerData.any((info) => info.providerId == 'password');

      // Not fully registered and trying to access a protected route → redirect
      if (!isFullyRegistered && !isPublic) return '/login';
      return null; // No redirect needed
    },
    routes: [
      // === AUTH FLOW ===
      GoRoute(
        path: '/splash',
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        name: 'forgotPassword',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/phone',
        name: 'phone',
        builder: (context, state) => const PhoneInputScreen(),
      ),
      GoRoute(
        path: '/otp',
        name: 'otp',
        builder: (context, state) => const OtpScreen(),
      ),
      GoRoute(
        path: '/create-password',
        name: 'createPassword',
        builder: (context, state) => const CreatePasswordScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        name: 'onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/widget-guide',
        name: 'widgetGuide',
        builder: (context, state) => WidgetGuideScreen(),
      ),

      // === MAIN APP ===
      GoRoute(
        path: '/home',
        name: 'home',
        builder: (context, state) => const HomeScreen(),
      ),

      // === REMINDER FLOW ===
      GoRoute(
        path: '/select-recipient',
        name: 'selectRecipient',
        builder: (context, state) => const SelectRecipientScreen(),
      ),
      GoRoute(
        path: '/create-reminder',
        name: 'createReminder',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return CreateReminderScreen(
            recipientId: extra?['recipientId'] as String? ?? '',
            recipientName: extra?['recipientName'] as String? ?? SG.friends,
          );
        },
      ),
      GoRoute(
        path: '/time-picker',
        name: 'timePicker',
        builder: (context, state) => const TimePickerScreen(),
      ),
      GoRoute(
        path: '/confirm-send',
        name: 'confirmSend',
        builder: (context, state) => const ConfirmSendScreen(),
      ),
      GoRoute(
        path: '/send-success',
        name: 'sendSuccess',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return SendSuccessScreen(
            recipientName: extra?['recipientName'] as String? ?? SG.friends,
          );
        },
      ),

      // === WIDGET & CAMERA ===
      GoRoute(
        path: '/camera-proof',
        name: 'cameraProof',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return CameraProofScreen(
            task: extra?['task'] as TaskModel?,
            taskTitle: extra?['taskTitle'] as String?,
            senderName: extra?['senderName'] as String?,
          );
        },
      ),
      GoRoute(
        path: '/proof-success',
        name: 'proofSuccess',
        builder: (context, state) => const ProofSuccessScreen(),
      ),
      GoRoute(
        path: '/connect-friend',
        name: 'connectFriend',
        builder: (context, state) => const ConnectFriendScreen(),
      ),

      // === PROFILE & SOCIAL ===
      GoRoute(
        path: '/profile',
        name: 'profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/settings',
        name: 'settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/edit-profile',
        name: 'edit-profile',
        builder: (context, state) => const EditProfileScreen(),
      ),
      GoRoute(
        path: '/history',
        name: 'history',
        builder: (context, state) => const CompletionHistoryScreen(),
      ),
      GoRoute(
        path: '/streaks',
        name: 'streaks',
        builder: (context, state) => const StreaksScreen(),
      ),
      GoRoute(
        path: '/unlock-gift',
        name: 'unlockGift',
        builder: (context, state) => const UnlockGiftScreen(),
      ),

      // === NOTIFICATIONS & TASKS ===
      GoRoute(
        path: '/notifications',
        name: 'notifications',
        builder: (context, state) => const NotificationsInboxScreen(),
      ),
      GoRoute(
        path: '/buzz',
        name: 'buzz',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return BuzzScreen(
            senderName: extra?['senderName'] as String? ?? SG.friends,
            taskContent: extra?['taskContent'] as String? ?? SG.reminder,
            task: extra?['task'] as TaskModel?,
          );
        },
      ),
      GoRoute(
        path: '/task-cards',
        name: 'taskCards',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return TaskCardsScreen(
            initialTaskId: extra?['initialTaskId'] as String?,
          );
        },
      ),
      GoRoute(
        path: '/premium',
        name: 'premium',
        builder: (context, state) => const PremiumScreen(),
      ),
      GoRoute(
        path: '/stats',
        name: 'stats',
        builder: (context, state) => const StatsScreen(),
      ),
      GoRoute(
        path: '/friend-profile/:uid',
        name: 'friendProfile',
        builder: (context, state) {
          final uid = state.pathParameters['uid']!;
          return FriendProfileScreen(friendUid: uid);
        },
      ),
      GoRoute(
        path: '/urgent-buzz',
        name: 'urgentBuzz',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return UrgentBuzzScreen(
            senderName: extra?['senderName'] as String? ?? SG.friends,
            taskTitle: extra?['taskTitle'] as String? ?? SG.reminder,
            message: extra?['message'] as String? ?? SG.youGotBuzzed,
          );
        },
      ),
      GoRoute(
        path: '/send-buzz',
        name: 'sendBuzz',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return SendBuzzScreen(
            recipientName: extra?['recipientName'] as String? ?? SG.you,
            taskId: extra?['taskId'] as String?,
          );
        },
      ),

      // === NEW SCREENS ===
      GoRoute(
        path: '/message-composer',
        name: 'messageComposer',
        builder: (context, state) => const MessageComposerScreen(),
      ),
      GoRoute(
        path: '/widget-style',
        name: 'widgetStyle',
        builder: (context, state) => const WidgetStyleScreen(),
      ),
      GoRoute(
        path: '/permission',
        name: 'permission',
        builder: (context, state) => PermissionScreen(),
      ),
      GoRoute(
        path: '/home-urgent',
        name: 'homeUrgent',
        builder: (context, state) => const HomeUrgentScreen(),
      ),
      GoRoute(
        path: '/photo-review',
        name: 'photoReview',
        builder: (context, state) => const PhotoReviewScreen(),
      ),
      GoRoute(
        path: '/empty-task',
        name: 'emptyTask',
        builder: (context, state) => const EmptyTaskScreen(),
      ),
      GoRoute(
        path: '/view-proof',
        name: 'viewProof',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return ViewProofScreen(
            recipientName: extra?['recipientName'] as String? ?? SG.friends,
            taskContent: extra?['taskContent'] as String? ?? 'Task',
            proofPhotoUrl:
                extra?['proofPhotoUrl'] as String? ??
                'https://picsum.photos/seed/proof/400/600',
            taskId: extra?['taskId'] as String?,
            recipientAvatar: extra?['recipientAvatar'] as String?,
            isVideoProof: extra?['isVideoProof'] as bool? ?? false,
            completedAt: extra?['completedAt'] as DateTime?,
          );
        },
      ),
      GoRoute(
        path: '/onboarding-photo-proof',
        name: 'onboardingPhotoProof',
        builder: (context, state) => const OnboardingPhotoProofScreen(),
      ),
      GoRoute(
        path: '/completion-history',
        name: 'completionHistory',
        builder: (context, state) => const CompletionHistoryScreen(),
      ),
      GoRoute(
        path: '/privacy-policy',
        name: 'privacyPolicy',
        builder: (context, state) => const PrivacyPolicyScreen(),
      ),
      GoRoute(
        path: '/terms-of-service',
        name: 'termsOfService',
        builder: (context, state) => const TermsOfServiceScreen(),
      ),
      GoRoute(
        path: '/licenses',
        name: 'licenses',
        builder: (context, state) => const OpenSourceLicensesScreen(),
      ),
    ],
    errorBuilder:
        (context, state) =>
            Scaffold(body: Center(child: Text('Page not found'))),
  );
}
