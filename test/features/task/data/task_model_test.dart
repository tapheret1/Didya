import 'package:flutter_test/flutter_test.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:didya/features/task/data/task_model.dart';

void main() {
  group('ProofModel', () {
    test('fromMap parses photoUrl and capturedAt', () {
      final now = DateTime(2025, 6, 15, 10, 30);
      final map = {
        'photoUrl': 'https://example.com/proof.jpg',
        'capturedAt': Timestamp.fromDate(now),
      };
      final proof = ProofModel.fromMap(map);
      expect(proof.photoUrl, 'https://example.com/proof.jpg');
      expect(proof.capturedAt, now);
    });

    test('fromMap uses defaults for missing fields', () {
      final proof = ProofModel.fromMap({});
      expect(proof.photoUrl, '');
      // capturedAt should fallback to DateTime.now() — just check it's recent
      expect(
        proof.capturedAt.difference(DateTime.now()).inSeconds.abs() < 2,
        isTrue,
      );
    });

    test('toMap produces correct output', () {
      final now = DateTime(2025, 6, 15, 10, 30);
      final proof = ProofModel(photoUrl: 'url', capturedAt: now);
      final map = proof.toMap();
      expect(map['photoUrl'], 'url');
      expect(map['capturedAt'], isA<Timestamp>());
      expect((map['capturedAt'] as Timestamp).toDate(), now);
    });

    test('roundtrip fromMap ↔ toMap preserves data', () {
      final now = DateTime(2025, 1, 1, 12, 0);
      final original = ProofModel(photoUrl: 'test.jpg', capturedAt: now);
      final map = original.toMap();
      final restored = ProofModel.fromMap(map);
      expect(restored.photoUrl, original.photoUrl);
      expect(restored.capturedAt, original.capturedAt);
    });
  });

  group('TaskModel', () {
    final baseMap = <String, dynamic>{
      'senderId': 'sender1',
      'senderName': 'Alice',
      'senderAvatar': 'avatar.png',
      'recipientId': 'recipient1',
      'recipientName': 'Bob',
      'content': 'Buy groceries',
      'template': 'daily',
      'backgroundColor': '#FF0000',
      'createdAt': Timestamp.fromDate(DateTime(2025, 6, 15)),
      'scheduledAt': Timestamp.fromDate(DateTime(2025, 6, 16)),
      'deadline': Timestamp.fromDate(DateTime(2025, 6, 17)),
      'status': 'pending',
      'buzzedAt': Timestamp.fromDate(DateTime(2025, 6, 15, 10, 0)),
      'proof': {
        'photoUrl': 'proof.jpg',
        'capturedAt': Timestamp.fromDate(DateTime(2025, 6, 15, 11, 0)),
      },
      'reaction': '❤️',
      'rating': 5,
      'reviewText': 'Great job!',
      'recurringRule': 'daily',
      'isVideoProof': true,
    };

    test('fromMap parses all fields correctly', () {
      final task = TaskModel.fromMap(baseMap, id: 'task1');
      expect(task.id, 'task1');
      expect(task.senderId, 'sender1');
      expect(task.senderName, 'Alice');
      expect(task.senderAvatar, 'avatar.png');
      expect(task.recipientId, 'recipient1');
      expect(task.recipientName, 'Bob');
      expect(task.content, 'Buy groceries');
      expect(task.template, 'daily');
      expect(task.backgroundColor, '#FF0000');
      expect(task.createdAt, DateTime(2025, 6, 15));
      expect(task.scheduledAt, DateTime(2025, 6, 16));
      expect(task.deadline, DateTime(2025, 6, 17));
      expect(task.status, TaskStatus.pending);
      expect(task.buzzedAt, DateTime(2025, 6, 15, 10, 0));
      expect(task.proof, isNotNull);
      expect(task.proof!.photoUrl, 'proof.jpg');
      expect(task.reaction, '❤️');
      expect(task.rating, 5);
      expect(task.reviewText, 'Great job!');
      expect(task.recurringRule, 'daily');
      expect(task.isVideoProof, isTrue);
    });

    test('fromMap uses id from parameter over data', () {
      final taskWithParam = TaskModel.fromMap({
        'id': 'data_id',
      }, id: 'param_id');
      expect(taskWithParam.id, 'param_id');
    });

    test('fromMap falls back to data id when no parameter', () {
      final taskFromData = TaskModel.fromMap({'id': 'data_id'});
      expect(taskFromData.id, 'data_id');
    });

    test('fromMap uses defaults for missing fields', () {
      final task = TaskModel.fromMap({});
      expect(task.id, '');
      expect(task.senderId, '');
      expect(task.senderName, '');
      expect(task.senderAvatar, isNull);
      expect(task.recipientId, '');
      expect(task.recipientName, '');
      expect(task.content, '');
      expect(task.template, isNull);
      expect(task.backgroundColor, '#FFB5C5');
      expect(task.status, TaskStatus.pending);
      expect(task.scheduledAt, isNull);
      expect(task.deadline, isNull);
      expect(task.buzzedAt, isNull);
      expect(task.proof, isNull);
      expect(task.reaction, isNull);
      expect(task.rating, isNull);
      expect(task.reviewText, isNull);
      expect(task.recurringRule, isNull);
      expect(task.isVideoProof, isFalse);
    });

    test('fromMap parses each TaskStatus correctly', () {
      for (final status in TaskStatus.values) {
        final task = TaskModel.fromMap({'status': status.name});
        expect(task.status, status, reason: 'Failed for ${status.name}');
      }
    });

    test('fromMap defaults to pending for unknown status', () {
      final task = TaskModel.fromMap({'status': 'unknown_status'});
      expect(task.status, TaskStatus.pending);
    });

    test('toMap produces correct output', () {
      final task = TaskModel.fromMap(baseMap, id: 'task1');
      final map = task.toMap();
      expect(map['senderId'], 'sender1');
      expect(map['senderName'], 'Alice');
      expect(map['recipientId'], 'recipient1');
      expect(map['content'], 'Buy groceries');
      expect(map['status'], 'pending');
      expect(map['isVideoProof'], isTrue);
      expect(map['proof'], isNotNull);
      expect(map['rating'], 5);
    });

    test('toMap with null optional fields', () {
      final task = TaskModel(
        id: '1',
        senderId: 's',
        senderName: 'S',
        recipientId: 'r',
        recipientName: 'R',
        content: 'c',
        createdAt: DateTime(2025, 1, 1),
      );
      final map = task.toMap();
      expect(map['scheduledAt'], isNull);
      expect(map['deadline'], isNull);
      expect(map['buzzedAt'], isNull);
      expect(map['proof'], isNull);
      expect(map['reaction'], isNull);
    });

    test('copyWith overrides specified fields', () {
      final original = TaskModel.fromMap(baseMap, id: 'task1');
      final copied = original.copyWith(
        content: 'New content',
        status: TaskStatus.done,
        rating: 3,
      );
      expect(copied.content, 'New content');
      expect(copied.status, TaskStatus.done);
      expect(copied.rating, 3);
      // Unchanged fields
      expect(copied.id, 'task1');
      expect(copied.senderId, 'sender1');
      expect(copied.recipientId, 'recipient1');
    });

    test('copyWith with no args returns equivalent task', () {
      final original = TaskModel.fromMap(baseMap, id: 'task1');
      final copied = original.copyWith();
      expect(copied.id, original.id);
      expect(copied.senderId, original.senderId);
      expect(copied.content, original.content);
      expect(copied.status, original.status);
    });

    test('roundtrip fromMap ↔ toMap preserves data', () {
      final original = TaskModel.fromMap(baseMap, id: 'task1');
      final map = original.toMap();
      final restored = TaskModel.fromMap(map, id: 'task1');
      expect(restored.senderId, original.senderId);
      expect(restored.senderName, original.senderName);
      expect(restored.recipientId, original.recipientId);
      expect(restored.content, original.content);
      expect(restored.status, original.status);
      expect(restored.isVideoProof, original.isVideoProof);
    });

    test('default constructor values', () {
      final task = TaskModel(
        id: '1',
        senderId: 's',
        senderName: 'S',
        recipientId: 'r',
        recipientName: 'R',
        content: 'c',
        createdAt: DateTime(2025, 1, 1),
      );
      expect(task.backgroundColor, '#FFB5C5');
      expect(task.status, TaskStatus.pending);
      expect(task.isVideoProof, isFalse);
    });
  });
}
