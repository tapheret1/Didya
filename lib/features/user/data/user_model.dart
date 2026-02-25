import 'package:cloud_firestore/cloud_firestore.dart';

/// User entity for Didya
class UserModel {
  final String uid;
  final String phoneNumber;
  final String displayName;
  final String? avatarUrl;
  final String? email;
  final DateTime createdAt;
  final String? fcmToken;
  final int streak;
  final bool isPremium;
  final DateTime? premiumExpiresAt;

  const UserModel({
    required this.uid,
    required this.phoneNumber,
    required this.displayName,
    this.avatarUrl,
    this.email,
    required this.createdAt,
    this.fcmToken,
    this.streak = 0,
    this.isPremium = false,
    this.premiumExpiresAt,
  });

  factory UserModel.fromMap(Map<String, dynamic> data, {String? uid}) {
    return UserModel(
      uid: uid ?? data['uid'] ?? '',
      phoneNumber: data['phoneNumber'] ?? '',
      displayName: data['displayName'] ?? '',
      avatarUrl: data['avatarUrl'],
      email: data['email'],
      createdAt: _parseDateTime(data['createdAt']),
      fcmToken: data['fcmToken'],
      streak: data['streak'] ?? 0,
      isPremium: data['isPremium'] ?? false,
      premiumExpiresAt: _parseNullableDateTime(data['premiumExpiresAt']),
    );
  }

  /// Full map (for reading / server-side use only)
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'phoneNumber': phoneNumber,
      'displayName': displayName,
      'avatarUrl': avatarUrl,
      'email': email,
      'createdAt': Timestamp.fromDate(createdAt),
      'fcmToken': fcmToken,
      'streak': streak,
      'isPremium': isPremium,
      'premiumExpiresAt':
          premiumExpiresAt != null
              ? Timestamp.fromDate(premiumExpiresAt!)
              : null,
    };
  }

  /// H-01 FIX: Client-safe map — excludes server-only fields
  /// (isPremium, streak, premiumExpiresAt, purchaseToken).
  /// Use this for client-side writes to Firestore.
  Map<String, dynamic> toClientMap() {
    return {
      'uid': uid,
      'phoneNumber': phoneNumber,
      'displayName': displayName,
      'avatarUrl': avatarUrl,
      'email': email,
      'createdAt': Timestamp.fromDate(createdAt),
      'fcmToken': fcmToken,
    };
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

  UserModel copyWith({
    String? uid,
    String? phoneNumber,
    String? displayName,
    String? avatarUrl,
    String? email,
    DateTime? createdAt,
    String? fcmToken,
    int? streak,
    bool? isPremium,
    DateTime? premiumExpiresAt,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      displayName: displayName ?? this.displayName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      email: email ?? this.email,
      createdAt: createdAt ?? this.createdAt,
      fcmToken: fcmToken ?? this.fcmToken,
      streak: streak ?? this.streak,
      isPremium: isPremium ?? this.isPremium,
      premiumExpiresAt: premiumExpiresAt ?? this.premiumExpiresAt,
    );
  }
}
