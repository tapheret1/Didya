import 'package:cloud_firestore/cloud_firestore.dart';

/// Task status
enum TaskStatus { pending, done, expired, buzzed, scheduled, rejected }

/// Proof embedded in task (not subcollection for MVP simplicity)
class ProofModel {
  final String photoUrl;
  final DateTime capturedAt;

  const ProofModel({required this.photoUrl, required this.capturedAt});

  factory ProofModel.fromMap(Map<String, dynamic> data) {
    return ProofModel(
      photoUrl: data['photoUrl'] ?? '',
      capturedAt: _parseDateTime(data['capturedAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {'photoUrl': photoUrl, 'capturedAt': Timestamp.fromDate(capturedAt)};
  }

  static DateTime _parseDateTime(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return DateTime.now();
  }
}

/// Task entity
class TaskModel {
  final String id;
  final String senderId;
  final String senderName;
  final String? senderAvatar;
  final String recipientId;
  final String recipientName;
  final String content;
  final String? template;
  final String backgroundColor;
  final DateTime createdAt;
  final DateTime? scheduledAt;
  final DateTime? deadline;
  final TaskStatus status;
  final DateTime? buzzedAt;
  final ProofModel? proof;
  final String? reaction;
  final int? rating;
  final String? reviewText;
  final String? recurringRule;
  final bool isVideoProof;

  const TaskModel({
    required this.id,
    required this.senderId,
    required this.senderName,
    this.senderAvatar,
    required this.recipientId,
    required this.recipientName,
    required this.content,
    this.template,
    this.backgroundColor = '#FFB5C5',
    required this.createdAt,
    this.scheduledAt,
    this.deadline,
    this.status = TaskStatus.pending,
    this.buzzedAt,
    this.proof,
    this.reaction,
    this.rating,
    this.reviewText,
    this.recurringRule,
    this.isVideoProof = false,
  });

  factory TaskModel.fromMap(Map<String, dynamic> data, {String? id}) {
    return TaskModel(
      id: id ?? data['id'] ?? '',
      senderId: data['senderId'] ?? '',
      senderName: data['senderName'] ?? '',
      senderAvatar: data['senderAvatar'],
      recipientId: data['recipientId'] ?? '',
      recipientName: data['recipientName'] ?? '',
      content: data['content'] ?? '',
      template: data['template'],
      backgroundColor: data['backgroundColor'] ?? '#FFB5C5',
      createdAt: _parseDateTime(data['createdAt']),
      scheduledAt: _parseNullableDateTime(data['scheduledAt']),
      deadline: _parseNullableDateTime(data['deadline']),
      status: TaskStatus.values.firstWhere(
        (e) => e.name == data['status'],
        orElse: () => TaskStatus.pending,
      ),
      buzzedAt: _parseNullableDateTime(data['buzzedAt']),
      proof: data['proof'] != null ? ProofModel.fromMap(data['proof']) : null,
      reaction: data['reaction'],
      rating: data['rating'],
      reviewText: data['reviewText'],
      recurringRule: data['recurringRule'],
      isVideoProof: data['isVideoProof'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'senderId': senderId,
      'senderName': senderName,
      'senderAvatar': senderAvatar,
      'recipientId': recipientId,
      'recipientName': recipientName,
      'content': content,
      'template': template,
      'backgroundColor': backgroundColor,
      'createdAt': Timestamp.fromDate(createdAt),
      'scheduledAt':
          scheduledAt != null ? Timestamp.fromDate(scheduledAt!) : null,
      'deadline': deadline != null ? Timestamp.fromDate(deadline!) : null,
      'status': status.name,
      'buzzedAt': buzzedAt != null ? Timestamp.fromDate(buzzedAt!) : null,
      'proof': proof?.toMap(),
      'reaction': reaction,
      'rating': rating,
      'reviewText': reviewText,
      'recurringRule': recurringRule,
      'isVideoProof': isVideoProof,
    };
  }

  TaskModel copyWith({
    String? id,
    String? senderId,
    String? senderName,
    String? senderAvatar,
    String? recipientId,
    String? recipientName,
    String? content,
    String? template,
    String? backgroundColor,
    DateTime? createdAt,
    DateTime? scheduledAt,
    DateTime? deadline,
    TaskStatus? status,
    DateTime? buzzedAt,
    ProofModel? proof,
    String? reaction,
    int? rating,
    String? reviewText,
    String? recurringRule,
    bool? isVideoProof,
  }) {
    return TaskModel(
      id: id ?? this.id,
      senderId: senderId ?? this.senderId,
      senderName: senderName ?? this.senderName,
      senderAvatar: senderAvatar ?? this.senderAvatar,
      recipientId: recipientId ?? this.recipientId,
      recipientName: recipientName ?? this.recipientName,
      content: content ?? this.content,
      template: template ?? this.template,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      createdAt: createdAt ?? this.createdAt,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      deadline: deadline ?? this.deadline,
      status: status ?? this.status,
      buzzedAt: buzzedAt ?? this.buzzedAt,
      proof: proof ?? this.proof,
      reaction: reaction ?? this.reaction,
      rating: rating ?? this.rating,
      reviewText: reviewText ?? this.reviewText,
      recurringRule: recurringRule ?? this.recurringRule,
      isVideoProof: isVideoProof ?? this.isVideoProof,
    );
  }

  /// Parse Firestore Timestamp or DateTime or fallback
  static DateTime _parseDateTime(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return DateTime.now();
  }

  static DateTime? _parseNullableDateTime(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }
}
