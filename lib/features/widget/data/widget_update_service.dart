import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../task/data/task_model.dart';
import '../../task/data/task_repository.dart';
import '../domain/widget_state_engine.dart';
import '../data/widget_update_bridge.dart';
import '../../../core/l10n/app_strings.dart';


/// Provider for widget update service
final widgetUpdateServiceProvider = Provider<WidgetUpdateService>((ref) {
  return WidgetUpdateService(ref);
});

/// Service that listens to Firestore changes and updates widget
///
/// Triggers update on:
/// - New task in inbox
/// - Task buzzed
/// - New proof (feedback)
/// - Deadline approaching
class WidgetUpdateService {
  final Ref _ref;
  StreamSubscription? _inboxSubscription;
  StreamSubscription? _outboxSubscription;
  Timer? _deadlineTimer;

  /// Track seen proofs to detect new ones
  final Set<String> _seenProofIds = {};

  /// Current user ID
  String? _currentUserId;

  WidgetUpdateService(this._ref);

  /// Start listening for task changes
  /// Call this when user logs in or app starts
  void startListening(String userId) {
    _currentUserId = userId;

    // Cancel existing subscriptions
    stopListening();

    // Listen to inbox tasks (I'm recipient)
    _inboxSubscription = _ref
        .read(taskRepositoryProvider)
        .watchInboxTasks(userId)
        .listen(_onInboxChanged);

    // Listen to outbox tasks for proof feedback (I'm sender)
    _outboxSubscription = _ref
        .read(taskRepositoryProvider)
        .watchOutboxTasks(userId)
        .listen(_onOutboxChanged);

    // Periodic timer for deadline checks (every minute)
    _deadlineTimer = Timer.periodic(
      const Duration(minutes: 1),
      (_) => _checkDeadlines(),
    );
  }

  /// Stop listening for changes
  /// Call this when user logs out
  void stopListening() {
    _inboxSubscription?.cancel();
    _inboxSubscription = null;
    _outboxSubscription?.cancel();
    _outboxSubscription = null;
    _deadlineTimer?.cancel();
    _deadlineTimer = null;
  }

  /// Handle inbox task changes (I'm recipient)
  void _onInboxChanged(List<TaskModel> tasks) {
    _updateWidget(tasks, isInbox: true);
  }

  /// Handle outbox task changes for feedback (I'm sender)
  void _onOutboxChanged(List<TaskModel> tasks) {
    // Check for new proofs (feedback)
    final tasksWithProof =
        tasks
            .where((t) => t.status == TaskStatus.done && t.proof != null)
            .toList();

    for (final task in tasksWithProof) {
      if (!_seenProofIds.contains(task.id)) {
        // New proof detected! This is feedback
        _seenProofIds.add(task.id);
        // Trigger widget update with feedback state
        _updateWidgetWithFeedback(task);
        return; // Show first new feedback
      }
    }
  }

  /// Check for approaching deadlines
  void _checkDeadlines() {
    // Re-compute widget state based on current time
    // This handles urgent threshold transitions
    if (_currentUserId != null) {
      _ref
          .read(taskRepositoryProvider)
          .listInboxTasks(_currentUserId!)
          .then(_onInboxChanged);
    }
  }

  /// Update widget with computed state
  void _updateWidget(List<TaskModel> tasks, {required bool isInbox}) {
    final now = DateTime.now();
    final payload = WidgetStateEngine.compute(
      tasks: tasks,
      now: now,
      seenProofIds: _seenProofIds,
    );

    // Send to native widget
    WidgetUpdateBridge.savePayload(payload.toJson());
  }

  /// Update widget with feedback state for new proof
  void _updateWidgetWithFeedback(TaskModel task) {
    WidgetUpdateBridge.updateWidget(
      state: 'feedback',
      title: task.recipientName,
      subtitle: SG.completedViewProof,
      proofThumb: task.proof?.photoUrl,
      accent: '#4CAF50',
    );
  }

  /// Mark proof as seen (call when user views proof)
  void markProofSeen(String taskId) {
    _seenProofIds.add(taskId);
    // Re-compute widget state
    if (_currentUserId != null) {
      _ref
          .read(taskRepositoryProvider)
          .listInboxTasks(_currentUserId!)
          .then(_onInboxChanged);
    }
  }

  /// Manual refresh (for Widget Center or pull-to-refresh)
  Future<void> manualRefresh() async {
    if (_currentUserId == null) {
      await WidgetUpdateBridge.setIdle();
      return;
    }

    try {
      final tasks = await _ref
          .read(taskRepositoryProvider)
          .listInboxTasks(_currentUserId!);
      _updateWidget(tasks, isInbox: true);
    } catch (e) {
      // Fallback to idle on error
      await WidgetUpdateBridge.setIdle();
    }
  }

  /// Force update to idle state
  Future<void> setIdle() async {
    await WidgetUpdateBridge.setIdle();
  }
}

/// Provider for initializing widget updates on app start
/// Use in main.dart or app initialization
class WidgetUpdateInitializer {
  static void initialize(WidgetRef ref, String userId) {
    final service = ref.read(widgetUpdateServiceProvider);
    service.startListening(userId);
  }

  static void dispose(WidgetRef ref) {
    final service = ref.read(widgetUpdateServiceProvider);
    service.stopListening();
  }
}
