import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'task_model.dart';
import '../../../core/l10n/app_strings.dart';

/// Riverpod provider
final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  return TaskRepository();
});

/// Inbox tasks stream provider (I'm recipient)
final inboxTasksProvider = StreamProvider.family<List<TaskModel>, String>((
  ref,
  recipientId,
) {
  final repo = ref.watch(taskRepositoryProvider);
  return repo.watchInboxTasks(recipientId);
});

/// Outbox tasks stream provider (I'm sender)
final outboxTasksProvider = StreamProvider.family<List<TaskModel>, String>((
  ref,
  senderId,
) {
  final repo = ref.watch(taskRepositoryProvider);
  return repo.watchOutboxTasks(senderId);
});

/// Firestore-backed Task Repository
class TaskRepository {
  final CollectionReference<Map<String, dynamic>> _tasksCol = FirebaseFirestore
      .instance
      .collection('tasks');

  /// Create new task
  Future<String> createTask(TaskModel task) async {
    try {
      final docRef = await _tasksCol.add(task.toMap());
      if (kDebugMode) {
        debugPrint('✅ Task created: ${docRef.id} - ${task.content}');
      }

      // Only notify recipient immediately for non-scheduled tasks
      if (task.status != TaskStatus.scheduled) {
        try {
          await FirebaseFirestore.instance.collection('notifications').add({
            'recipientId': task.recipientId,
            'type': 'new_task',
            'title': SG.taskNewTitle,
            'body': SG.taskAssignedBody(task.senderName, task.content),
            'senderId': task.senderId,
            'senderName': task.senderName,
            'senderAvatar': task.senderAvatar,
            'taskId': docRef.id,
            'createdAt': FieldValue.serverTimestamp(),
            'read': false,
          });
          if (kDebugMode) {
            debugPrint('📢 Task notification sent to ${task.recipientId}');
          }
        } catch (notifErr) {
          if (kDebugMode) {
            debugPrint('⚠️ Failed to send task notification: $notifErr');
          }
        }
      } else {
        if (kDebugMode) {
          debugPrint(
            '⏱ Task scheduled for ${task.scheduledAt} — no notification yet',
          );
        }
      }

      return docRef.id;
    } catch (e) {
      if (kDebugMode) debugPrint('❌ TaskRepository.createTask error: $e');
      rethrow;
    }
  }

  /// Activate a scheduled task: change status to pending + send notification.
  /// Uses a transaction to prevent duplicate notifications from concurrent calls.
  Future<void> activateScheduledTask(String taskId) async {
    try {
      final db = FirebaseFirestore.instance;
      // Use a transaction so the status check + update is atomic
      await db.runTransaction((txn) async {
        final docRef = _tasksCol.doc(taskId);
        final snapshot = await txn.get(docRef);
        if (!snapshot.exists) return;
        final data = snapshot.data()!;
        if (data['status'] != TaskStatus.scheduled.name) return;

        // Atomically update status
        txn.update(docRef, {'status': TaskStatus.pending.name});

        // Create notification inside transaction scope
        final notifRef = db.collection('notifications').doc();
        txn.set(notifRef, {
          'recipientId': data['recipientId'],
          'type': 'new_task',
          'title': SG.taskNewTitle,
          'body': SG.taskAssignedBody(
            data['senderName'] as String? ?? '',
            data['content'] as String? ?? '',
          ),
          'senderId': data['senderId'],
          'senderName': data['senderName'],
          'senderAvatar': data['senderAvatar'],
          'taskId': taskId,
          'createdAt': FieldValue.serverTimestamp(),
          'read': false,
        });
      });
      if (kDebugMode) {
        debugPrint('✅ Scheduled task $taskId activated → pending');
      }
    } catch (e) {
      if (kDebugMode) debugPrint('❌ activateScheduledTask error: $e');
    }
  }

  /// Get task by id
  Future<TaskModel?> getTask(String taskId) async {
    try {
      final doc = await _tasksCol.doc(taskId).get();
      if (!doc.exists || doc.data() == null) return null;
      return TaskModel.fromMap(doc.data()!, id: doc.id);
    } catch (e) {
      if (kDebugMode) debugPrint('❌ TaskRepository.getTask error: $e');
      return null;
    }
  }

  /// List inbox tasks (I'm recipient)
  Future<List<TaskModel>> listInboxTasks(String recipientId) async {
    try {
      final snapshot =
          await _tasksCol
              .where('recipientId', isEqualTo: recipientId)
              .orderBy('createdAt', descending: true)
              .get();
      return snapshot.docs
          .map((doc) => TaskModel.fromMap(doc.data(), id: doc.id))
          .toList();
    } catch (e) {
      if (kDebugMode) debugPrint('❌ TaskRepository.listInboxTasks error: $e');
      return [];
    }
  }

  /// Stream inbox tasks (realtime) — M-04: limited to 50 for performance
  Stream<List<TaskModel>> watchInboxTasks(String recipientId) {
    return _tasksCol
        .where('recipientId', isEqualTo: recipientId)
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs
                  .map((doc) => TaskModel.fromMap(doc.data(), id: doc.id))
                  .toList(),
        );
  }

  /// List outbox tasks (I'm sender)
  Future<List<TaskModel>> listOutboxTasks(String senderId) async {
    try {
      final snapshot =
          await _tasksCol
              .where('senderId', isEqualTo: senderId)
              .orderBy('createdAt', descending: true)
              .get();
      return snapshot.docs
          .map((doc) => TaskModel.fromMap(doc.data(), id: doc.id))
          .toList();
    } catch (e) {
      if (kDebugMode) debugPrint('❌ TaskRepository.listOutboxTasks error: $e');
      return [];
    }
  }

  /// Stream outbox tasks (realtime) — M-04: limited to 50 for performance
  Stream<List<TaskModel>> watchOutboxTasks(String senderId) {
    return _tasksCol
        .where('senderId', isEqualTo: senderId)
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs
                  .map((doc) => TaskModel.fromMap(doc.data(), id: doc.id))
                  .toList(),
        );
  }

  /// Mark task done with proof
  Future<void> markTaskDoneWithProof(
    String taskId,
    String proofUrl, {
    bool isVideoProof = false,
  }) async {
    try {
      await _tasksCol.doc(taskId).update({
        'status': TaskStatus.done.name,
        'isVideoProof': isVideoProof,
        'proof':
            ProofModel(photoUrl: proofUrl, capturedAt: DateTime.now()).toMap(),
      });
      if (kDebugMode) debugPrint('Task marked done: $taskId');

      // Notify the sender that the task is completed
      try {
        final taskDoc = await _tasksCol.doc(taskId).get();
        if (taskDoc.exists) {
          final data = taskDoc.data()!;
          final senderId = data['senderId'] as String? ?? '';
          final recipientName =
              data['recipientName'] as String? ?? SG.friendDefault;
          final recipientId = data['recipientId'] as String? ?? '';
          final taskContent = data['content'] as String? ?? 'task';

          if (senderId.isNotEmpty) {
            await FirebaseFirestore.instance.collection('notifications').add({
              'recipientId': senderId,
              'type': 'task_done',
              'title': SG.taskCompletedTitle,
              'body': SG.taskCompletedBody(recipientName, taskContent),
              'senderId': recipientId,
              'senderName': recipientName,
              'taskId': taskId,
              'createdAt': FieldValue.serverTimestamp(),
              'read': false,
            });
            if (kDebugMode) {
              debugPrint('Task done notification sent to $senderId');
            }
          }
        }
      } catch (notifErr) {
        if (kDebugMode) {
          debugPrint('Failed to send task done notification: $notifErr');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('TaskRepository.markTaskDoneWithProof error: $e');
      }
      rethrow;
    }
  }

  /// Buzz task (sender nudges recipient)
  /// [buzzLevel]: 0=nhẹ nhàng, 1=sôi nổi, 2=chấn động
  Future<void> buzzTask(String taskId, {int buzzLevel = 1}) async {
    final level = buzzLevel.clamp(0, 2);

    if (kDebugMode) {
      debugPrint('🔔 buzzTask START: taskId=$taskId, level=$level');
    }

    final callable = FirebaseFunctions.instance.httpsCallable('sendBuzz');
    final result = await callable.call({'taskId': taskId, 'buzzLevel': level});
    if (kDebugMode) {
      debugPrint('🔔 buzzTask: callable success ${result.data}');
    }
  }

  /// Add reaction to task and notify the proof submitter
  /// M-07 FIX: Uses Firestore transaction for atomic read-check-write
  Future<void> addReaction(
    String taskId,
    String reaction, {
    String? reactorName,
    String? reactorId,
  }) async {
    try {
      bool shouldNotify = false;
      String recipientId = '';
      String taskContent = 'task';

      // Atomic read-check-write to prevent race conditions
      await FirebaseFirestore.instance.runTransaction((txn) async {
        final taskDoc = await txn.get(_tasksCol.doc(taskId));
        if (!taskDoc.exists) return;
        final data = taskDoc.data()!;
        final existingReaction = data['reaction'] as String?;

        // Always update the reaction
        txn.update(_tasksCol.doc(taskId), {'reaction': reaction});

        // Only flag for notification if reaction actually changed
        if (existingReaction != reaction) {
          shouldNotify = true;
          recipientId = data['recipientId'] as String? ?? '';
          taskContent = data['content'] as String? ?? 'task';
        }
      });

      if (!shouldNotify) {
        if (kDebugMode) {
          debugPrint('ℹ️ Same reaction "$reaction" — skipping notification');
        }
      }

      // Send notification outside transaction (not a Firestore op that
      // needs atomicity, and keeps transaction lightweight)
      if (shouldNotify && recipientId.isNotEmpty) {
        await FirebaseFirestore.instance.collection('notifications').add({
          'recipientId': recipientId,
          'type': 'reaction',
          'title': SG.reactionNewTitle,
          'body': SG.senderReacted(
            reactorName ?? SG.friendDefault,
            reaction,
            taskContent,
          ),
          'senderId': reactorId ?? '',
          'senderName': reactorName ?? SG.friendDefault,
          'taskId': taskId,
          'createdAt': FieldValue.serverTimestamp(),
          'read': false,
        });
        if (kDebugMode) {
          debugPrint('✅ Reaction notification sent to $recipientId');
        }
      }
    } catch (e) {
      if (kDebugMode) debugPrint('❌ TaskRepository.addReaction error: $e');
      rethrow;
    }
  }

  /// Delete task + notify the recipient that the task was deleted
  Future<void> deleteTaskWithNotification(
    String taskId, {
    String? senderName,
  }) async {
    try {
      // Step 1: Read task data before deleting
      final taskDoc = await _tasksCol.doc(taskId).get();
      if (!taskDoc.exists) {
        await _tasksCol.doc(taskId).delete();
        return;
      }
      final data = taskDoc.data()!;
      final recipientId = data['recipientId'] as String? ?? '';
      final taskContent = data['content'] as String? ?? 'task';
      final sName =
          senderName ?? data['senderName'] as String? ?? SG.friendDefault;
      final senderId = data['senderId'] as String? ?? '';

      // Step 2: Delete the task
      await _tasksCol.doc(taskId).delete();
      if (kDebugMode) debugPrint('🗑️ Task deleted: $taskId');

      // Step 3: Notify recipient
      if (recipientId.isNotEmpty) {
        await FirebaseFirestore.instance.collection('notifications').add({
          'recipientId': recipientId,
          'type': 'task_deleted',
          'title': SG.taskDeletedTitle,
          'body': SG.taskDeletedBody(sName, taskContent),
          'senderId': senderId,
          'senderName': sName,
          'senderAvatar': data['senderAvatar'],
          'taskId': taskId,
          'createdAt': FieldValue.serverTimestamp(),
          'read': false,
        });
        if (kDebugMode) {
          debugPrint('🗑️ Delete notification sent to $recipientId');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ TaskRepository.deleteTaskWithNotification error: $e');
      }
      rethrow;
    }
  }

  /// Expire overdue task — update status + notify sender
  Future<void> expireTask(String taskId) async {
    try {
      // Step 1: Update task status
      await _tasksCol.doc(taskId).update({
        'status': TaskStatus.expired.name,
        'expiredAt': Timestamp.fromDate(DateTime.now()),
      });
      if (kDebugMode) {
        debugPrint('⏰ expireTask: task $taskId marked as expired');
      }

      // Step 2: Read task to get sender info
      final taskDoc = await _tasksCol.doc(taskId).get();
      if (!taskDoc.exists) return;

      final data = taskDoc.data()!;
      final senderId = data['senderId'] as String? ?? '';
      final recipientName =
          data['recipientName'] as String? ?? SG.friendDefault;
      final recipientId = data['recipientId'] as String? ?? '';
      final taskContent = data['content'] as String? ?? 'task';

      if (senderId.isEmpty) return;

      // Step 3: Notify sender that the task expired
      await FirebaseFirestore.instance.collection('notifications').add({
        'recipientId': senderId,
        'type': 'task_expired',
        'title': SG.taskOverdueTitle,
        'body': SG.taskOverdueBody(recipientName, taskContent),
        'senderId': recipientId,
        'senderName': recipientName,
        'senderAvatar': data['recipientAvatar'],
        'taskId': taskId,
        'createdAt': FieldValue.serverTimestamp(),
        'read': false,
      });
      if (kDebugMode) {
        debugPrint('⏰ expireTask: notification sent to sender $senderId');
      }
    } catch (e) {
      if (kDebugMode) debugPrint('❌ TaskRepository.expireTask error: $e');
      // Don't rethrow — auto-expire should be silent
    }
  }

  /// Reject task — recipient declines, notify sender
  Future<void> rejectTask(
    String taskId, {
    String reason = 'busy',
    String? recipientName,
  }) async {
    try {
      // Step 1: Update task status
      await _tasksCol.doc(taskId).update({
        'status': TaskStatus.rejected.name,
        'rejectedAt': Timestamp.fromDate(DateTime.now()),
        'rejectReason': reason,
      });
      if (kDebugMode) {
        debugPrint('❌ rejectTask: task $taskId updated to rejected');
      }

      // Step 2: Read task to get sender info
      final taskDoc = await _tasksCol.doc(taskId).get();
      if (!taskDoc.exists) return;

      final data = taskDoc.data()!;
      final senderId = data['senderId'] as String? ?? '';
      final taskContent = data['content'] as String? ?? 'task';
      final rName =
          recipientName ?? data['recipientName'] as String? ?? SG.friendDefault;

      if (senderId.isEmpty) {
        if (kDebugMode) {
          debugPrint('❌ rejectTask: senderId is EMPTY, skipping notification');
        }
        return;
      }

      // Step 3: Map reason to Vietnamese label
      final reasonLabel = switch (reason) {
        'busy' => SG.busyReason,
        'done' => SG.alreadyDoneReason,
        'reject' => SG.rejectReasonWontDo,
        _ => SG.rejectReasonDefault,
      };

      // Step 4: Create notification doc to trigger Cloud Function
      await FirebaseFirestore.instance.collection('notifications').add({
        'recipientId': senderId,
        'type': 'task_rejected',
        'title': SG.taskRejectedTitle,
        'body': SG.senderDeclined(rName, taskContent, reasonLabel),
        'senderId': data['recipientId'] ?? '',
        'senderName': rName,
        'senderAvatar': data['recipientAvatar'],
        'taskId': taskId,
        'rejectReason': reason,
        'createdAt': FieldValue.serverTimestamp(),
        'read': false,
      });
      if (kDebugMode) {
        debugPrint('❌ rejectTask: notification sent to sender $senderId');
      }
    } catch (e) {
      if (kDebugMode) debugPrint('❌ TaskRepository.rejectTask error: $e');
      rethrow;
    }
  }

  /// Update task status
  Future<void> updateStatus(String taskId, TaskStatus status) async {
    try {
      await _tasksCol.doc(taskId).update({'status': status.name});
    } catch (e) {
      if (kDebugMode) debugPrint('❌ TaskRepository.updateStatus error: $e');
      rethrow;
    }
  }

  /// Add star rating and review text to a task (Premium feature)
  Future<void> addRating(
    String taskId,
    int rating, {
    String? reviewText,
    String? reviewerName,
    String? reviewerId,
  }) async {
    try {
      await _tasksCol.doc(taskId).update({
        'rating': rating,
        'reviewText': reviewText,
      });

      // Notify the recipient (person who completed the task) about the rating
      final taskDoc = await _tasksCol.doc(taskId).get();
      if (taskDoc.exists) {
        final data = taskDoc.data()!;
        final recipientId = data['recipientId'] as String? ?? '';
        final taskContent = data['content'] as String? ?? 'task';

        if (recipientId.isNotEmpty) {
          final stars = '⭐' * rating;
          await FirebaseFirestore.instance.collection('notifications').add({
            'recipientId': recipientId,
            'type': 'rating',
            'title': SG.ratingNotifTitle(stars),
            'body': SG.senderRated(
              reviewerName ?? SG.friendDefault,
              rating,
              reviewText,
              taskContent,
            ),
            'senderId': reviewerId ?? '',
            'senderName': reviewerName ?? SG.friendDefault,
            'taskId': taskId,
            'createdAt': FieldValue.serverTimestamp(),
            'read': false,
          });
          if (kDebugMode) {
            debugPrint('✅ Rating notification sent to $recipientId');
          }
        }
      }
    } catch (e) {
      if (kDebugMode) debugPrint('❌ TaskRepository.addRating error: $e');
      rethrow;
    }
  }
}
