import 'package:cloud_firestore/cloud_firestore.dart';

/// Friend entity stored in /friends/{ownerUid}/items/{friendUid}
class FriendModel {
  final String friendUid;
  final String displayName;
  final String? avatarUrl;
  final DateTime addedAt;

  const FriendModel({
    required this.friendUid,
    required this.displayName,
    this.avatarUrl,
    required this.addedAt,
  });

  factory FriendModel.fromMap(Map<String, dynamic> data, {String? id}) {
    return FriendModel(
      friendUid: id ?? data['friendUid'] ?? '',
      displayName: data['displayName'] ?? '',
      avatarUrl: data['avatarUrl'],
      addedAt: _parseDateTime(data['addedAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'friendUid': friendUid,
      'displayName': displayName,
      'avatarUrl': avatarUrl,
      'addedAt': Timestamp.fromDate(addedAt),
    };
  }

  /// Backward-compatible getters used by presentation layer
  String get friendName => displayName;
  String? get friendAvatar => avatarUrl;
  // Status tracking not implemented yet — removed fake 'active' getter

  static DateTime _parseDateTime(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return DateTime.now();
  }
}

/// Invite entity stored in /invites/{code}
class InviteModel {
  final String code;
  final String senderUid;
  final String senderName;
  final DateTime createdAt;
  final DateTime expiresAt;
  final String? usedBy;

  const InviteModel({
    required this.code,
    required this.senderUid,
    required this.senderName,
    required this.createdAt,
    required this.expiresAt,
    this.usedBy,
  });

  bool get isExpired => DateTime.now().isAfter(expiresAt);
  bool get isUsed => usedBy != null;

  factory InviteModel.fromMap(Map<String, dynamic> data, {String? code}) {
    return InviteModel(
      code: code ?? data['code'] ?? '',
      senderUid: data['senderUid'] ?? '',
      senderName: data['senderName'] ?? '',
      createdAt: _parseDateTime(data['createdAt']),
      expiresAt: _parseDateTime(data['expiresAt']),
      usedBy: data['usedBy'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'code': code,
      'senderUid': senderUid,
      'senderName': senderName,
      'createdAt': Timestamp.fromDate(createdAt),
      'expiresAt': Timestamp.fromDate(expiresAt),
      'usedBy': usedBy,
    };
  }

  static DateTime _parseDateTime(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return DateTime.now();
  }
}
