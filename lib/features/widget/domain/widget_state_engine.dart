import '../../task/data/task_model.dart';
import '../../../core/l10n/app_strings.dart';

/// Widget state priority levels
/// Renamed to DidyaWidgetState to avoid conflict with Flutter's WidgetState
enum DidyaWidgetState {
  /// 1) Proof mới chưa xem (feedback)
  feedback,

  /// 2) Urgent: buzzed OR deadline < threshold OR overdue
  urgent,

  /// 3) Active: task pending within normal timeframe
  active,

  /// 4) Idle: no tasks
  idle,
}

/// Minimal payload for Android/iOS widget
class WidgetPayload {
  final DidyaWidgetState state;
  final String? title;
  final String? subtitle;
  final DateTime? deadline;
  final String? accent; // hex color
  final String? proofThumb; // thumbnail URL
  final String? avatarUrl; // sender avatar URL
  final String? senderName; // sender display name
  final int taskCount; // total pending tasks

  WidgetPayload({
    required this.state,
    this.title,
    this.subtitle,
    this.deadline,
    this.accent,
    this.proofThumb,
    this.avatarUrl,
    this.senderName,
    this.taskCount = 0,
  });

  Map<String, dynamic> toJson() {
    return {
      'state': state.name,
      if (title != null) 'title': title,
      if (subtitle != null) 'subtitle': subtitle,
      if (deadline != null) 'deadline': deadline!.toIso8601String(),
      if (accent != null) 'accent': accent,
      if (proofThumb != null) 'proofThumb': proofThumb,
      if (avatarUrl != null) 'avatarUrl': avatarUrl,
      if (senderName != null) 'senderName': senderName,
      'taskCount': taskCount,
    };
  }

  factory WidgetPayload.idle() {
    return WidgetPayload(
      state: DidyaWidgetState.idle,
      title: SG.allTasksDone,
      subtitle: SG.youAreAwesome,
    );
  }

  @override
  String toString() => 'WidgetPayload(${toJson()})';
}

/// Engine to compute widget state from user's tasks
class WidgetStateEngine {
  /// Urgent threshold: tasks due within this duration are "urgent"
  static const Duration urgentThreshold = Duration(hours: 2);

  /// Compute widget payload for a given user
  ///
  /// Priority order:
  /// 1) Feedback - proof mới (feedback seen = false) -> feedback state
  /// 2) Urgent - buzzed OR deadline < now + urgentThreshold OR overdue
  /// 3) Active - pending task with normal deadline
  /// 4) Idle - no pending tasks
  static WidgetPayload compute({
    required List<TaskModel> tasks,
    required DateTime now,
    Set<String>? seenProofIds,
  }) {
    seenProofIds ??= {};

    // Filter out scheduled tasks that haven't started yet
    final visibleTasks =
        tasks.where((t) {
          if (t.scheduledAt != null && t.scheduledAt!.isAfter(now)) {
            return false; // Not visible yet
          }
          return true;
        }).toList();

    // Check for feedback state (unseen proofs)
    final feedbackTask = _findFeedbackTask(visibleTasks, seenProofIds);
    if (feedbackTask != null) {
      return WidgetPayload(
        state: DidyaWidgetState.feedback,
        title: feedbackTask.senderName,
        subtitle: SG.completedViewProof,
        proofThumb: feedbackTask.proof?.photoUrl,
        accent: '#4CAF50',
        avatarUrl: feedbackTask.senderAvatar,
        senderName: feedbackTask.senderName,
      );
    }

    // Filter to pending tasks only, SKIP overdue tasks
    final pendingTasks =
        visibleTasks
            .where(
              (t) =>
                  (t.status == TaskStatus.pending ||
                      t.status == TaskStatus.buzzed) &&
                  // Skip tasks that are already past deadline
                  (t.deadline == null || t.deadline!.isAfter(now)),
            )
            .toList();

    if (pendingTasks.isEmpty) {
      return WidgetPayload.idle();
    }

    // Check for urgent tasks (buzzed or near deadline)
    final urgentTask = _findUrgentTask(pendingTasks, now);
    if (urgentTask != null) {
      final isBuzzed = urgentTask.status == TaskStatus.buzzed;

      return WidgetPayload(
        state: DidyaWidgetState.urgent,
        title: urgentTask.content,
        subtitle:
            isBuzzed
                ? SG.senderUrgentWait(urgentTask.senderName)
                : SG.nearDeadline,
        deadline: urgentTask.deadline,
        accent: '#FF5252',
        avatarUrl: urgentTask.senderAvatar,
        senderName: urgentTask.senderName,
        taskCount: pendingTasks.length,
      );
    }

    // Active state - pick the earliest upcoming deadline task
    final activeTask = _findEarliestDeadlineTask(pendingTasks);
    return WidgetPayload(
      state: DidyaWidgetState.active,
      title: activeTask.content,
      subtitle: SG.fromSenderName(activeTask.senderName),
      deadline: activeTask.deadline,
      accent: '#F9F506',
      avatarUrl: activeTask.senderAvatar,
      senderName: activeTask.senderName,
      taskCount: pendingTasks.length,
    );
  }

  /// Find task with unseen proof
  static TaskModel? _findFeedbackTask(
    List<TaskModel> tasks,
    Set<String> seenProofIds,
  ) {
    for (final task in tasks) {
      if (task.status == TaskStatus.done &&
          task.proof != null &&
          !seenProofIds.contains(task.id)) {
        return task;
      }
    }
    return null;
  }

  /// Find urgent task (buzzed or near deadline — overdue tasks are already filtered out)
  static TaskModel? _findUrgentTask(List<TaskModel> tasks, DateTime now) {
    final urgentDeadline = now.add(urgentThreshold);

    // Priority: buzzed > near deadline
    TaskModel? buzzedTask;
    TaskModel? nearDeadlineTask;

    for (final task in tasks) {
      // Buzzed takes priority
      if (task.status == TaskStatus.buzzed) {
        if (buzzedTask == null ||
            (task.buzzedAt != null &&
                (buzzedTask.buzzedAt == null ||
                    task.buzzedAt!.isAfter(buzzedTask.buzzedAt!)))) {
          buzzedTask = task;
        }
      }

      // Near deadline (within urgentThreshold)
      if (task.deadline != null &&
          task.deadline!.isAfter(now) &&
          task.deadline!.isBefore(urgentDeadline)) {
        if (nearDeadlineTask == null ||
            task.deadline!.isBefore(nearDeadlineTask.deadline!)) {
          nearDeadlineTask = task;
        }
      }
    }

    // Return in priority order
    return buzzedTask ?? nearDeadlineTask;
  }

  /// Find task with earliest deadline (for active state)
  static TaskModel _findEarliestDeadlineTask(List<TaskModel> tasks) {
    return tasks.reduce((a, b) {
      if (a.deadline == null) return b;
      if (b.deadline == null) return a;
      return a.deadline!.isBefore(b.deadline!) ? a : b;
    });
  }
}
