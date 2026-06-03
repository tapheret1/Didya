import 'package:flutter_test/flutter_test.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:didya/features/user/data/user_model.dart';

void main() {
  group('UserModel', () {
    final baseDate = DateTime(2025, 6, 15, 10, 30);
    final premiumExpiry = DateTime(2026, 6, 15);

    final fullMap = <String, dynamic>{
      'uid': 'user123',
      'phoneNumber': '0912345678',
      'displayName': 'Alice',
      'avatarUrl': 'https://example.com/avatar.jpg',
      'email': 'alice@didya.app',
      'createdAt': Timestamp.fromDate(baseDate),
      'fcmToken': 'fcm_token_xyz',
      'streak': 7,
      'isPremium': true,
      'premiumExpiresAt': Timestamp.fromDate(premiumExpiry),
    };

    test('fromMap parses all fields correctly', () {
      final user = UserModel.fromMap(fullMap);
      expect(user.uid, 'user123');
      expect(user.phoneNumber, '0912345678');
      expect(user.displayName, 'Alice');
      expect(user.avatarUrl, 'https://example.com/avatar.jpg');
      expect(user.email, 'alice@didya.app');
      expect(user.createdAt, baseDate);
      expect(user.fcmToken, 'fcm_token_xyz');
      expect(user.streak, 7);
      expect(user.isPremium, isTrue);
      expect(user.premiumExpiresAt, premiumExpiry);
    });

    test('fromMap uses uid parameter over data', () {
      final user = UserModel.fromMap(fullMap, uid: 'override_uid');
      expect(user.uid, 'override_uid');
    });

    test('fromMap falls back to data uid when no parameter', () {
      final user = UserModel.fromMap({'uid': 'data_uid'});
      expect(user.uid, 'data_uid');
    });

    test('fromMap uses defaults for missing fields', () {
      final user = UserModel.fromMap({});
      expect(user.uid, '');
      expect(user.phoneNumber, '');
      expect(user.displayName, '');
      expect(user.avatarUrl, isNull);
      expect(user.email, isNull);
      expect(user.fcmToken, isNull);
      expect(user.streak, 0);
      expect(user.isPremium, isFalse);
      expect(user.premiumExpiresAt, isNull);
      // createdAt fallback to DateTime.now()
      expect(
        user.createdAt.difference(DateTime.now()).inSeconds.abs() < 2,
        isTrue,
      );
    });

    test('fromMap parses DateTime values (non-Timestamp)', () {
      final user = UserModel.fromMap({
        'createdAt': baseDate,
        'premiumExpiresAt': premiumExpiry,
      });
      expect(user.createdAt, baseDate);
      expect(user.premiumExpiresAt, premiumExpiry);
    });

    test('toMap produces correct output', () {
      final user = UserModel.fromMap(fullMap);
      final map = user.toMap();
      expect(map['uid'], 'user123');
      expect(map['phoneNumber'], '0912345678');
      expect(map['displayName'], 'Alice');
      expect(map['avatarUrl'], 'https://example.com/avatar.jpg');
      expect(map['email'], 'alice@didya.app');
      expect(map['createdAt'], isA<Timestamp>());
      expect((map['createdAt'] as Timestamp).toDate(), baseDate);
      expect(map['fcmToken'], 'fcm_token_xyz');
      expect(map['streak'], 7);
      expect(map['isPremium'], isTrue);
      expect(map['premiumExpiresAt'], isA<Timestamp>());
      expect((map['premiumExpiresAt'] as Timestamp).toDate(), premiumExpiry);
    });

    test('toMap handles null optional fields', () {
      final user = UserModel(
        uid: 'u1',
        phoneNumber: '0912345678',
        displayName: 'Bob',
        createdAt: baseDate,
      );
      final map = user.toMap();
      expect(map['avatarUrl'], isNull);
      expect(map['email'], isNull);
      expect(map['fcmToken'], isNull);
      expect(map['premiumExpiresAt'], isNull);
    });

    test('roundtrip fromMap ↔ toMap preserves data', () {
      final original = UserModel.fromMap(fullMap);
      final map = original.toMap();
      final restored = UserModel.fromMap(map);
      expect(restored.uid, original.uid);
      expect(restored.phoneNumber, original.phoneNumber);
      expect(restored.displayName, original.displayName);
      expect(restored.avatarUrl, original.avatarUrl);
      expect(restored.email, original.email);
      expect(restored.createdAt, original.createdAt);
      expect(restored.fcmToken, original.fcmToken);
      expect(restored.streak, original.streak);
      expect(restored.isPremium, original.isPremium);
      expect(restored.premiumExpiresAt, original.premiumExpiresAt);
    });
  });

  group('UserModel.toClientMap (H-01 Security)', () {
    test('excludes server-only fields', () {
      final user = UserModel(
        uid: 'u1',
        phoneNumber: '0912345678',
        displayName: 'Alice',
        createdAt: DateTime(2025, 1, 1),
        streak: 10,
        isPremium: true,
        premiumExpiresAt: DateTime(2026, 1, 1),
      );
      final clientMap = user.toClientMap();

      // Must NOT contain server-only fields
      expect(clientMap.containsKey('streak'), isFalse);
      expect(clientMap.containsKey('isPremium'), isFalse);
      expect(clientMap.containsKey('premiumExpiresAt'), isFalse);
      expect(clientMap.containsKey('purchaseToken'), isFalse);
    });

    test('includes client-safe fields', () {
      final user = UserModel(
        uid: 'u1',
        phoneNumber: '0912345678',
        displayName: 'Alice',
        avatarUrl: 'avatar.png',
        email: 'alice@didya.app',
        createdAt: DateTime(2025, 1, 1),
        fcmToken: 'token',
      );
      final clientMap = user.toClientMap();

      expect(clientMap['uid'], 'u1');
      expect(clientMap['phoneNumber'], '0912345678');
      expect(clientMap['displayName'], 'Alice');
      expect(clientMap['avatarUrl'], 'avatar.png');
      expect(clientMap['email'], 'alice@didya.app');
      expect(clientMap['createdAt'], isA<Timestamp>());
      expect(clientMap['fcmToken'], 'token');
    });

    test('toClientMap and toMap have different key sets', () {
      final user = UserModel(
        uid: 'u1',
        phoneNumber: '0912345678',
        displayName: 'Alice',
        createdAt: DateTime(2025, 1, 1),
        streak: 5,
        isPremium: true,
      );
      final fullKeys = user.toMap().keys.toSet();
      final clientKeys = user.toClientMap().keys.toSet();

      // Full map has more keys than client map
      expect(fullKeys.length, greaterThan(clientKeys.length));
      // Client keys are a subset of full keys
      expect(fullKeys.containsAll(clientKeys), isTrue);
    });
  });

  group('UserModel.copyWith', () {
    final original = UserModel(
      uid: 'u1',
      phoneNumber: '0912345678',
      displayName: 'Alice',
      avatarUrl: 'old.jpg',
      email: 'alice@didya.app',
      createdAt: DateTime(2025, 1, 1),
      fcmToken: 'token',
      streak: 5,
      isPremium: false,
    );

    test('overrides specified fields', () {
      final copied = original.copyWith(
        displayName: 'New Name',
        streak: 10,
        isPremium: true,
      );
      expect(copied.displayName, 'New Name');
      expect(copied.streak, 10);
      expect(copied.isPremium, isTrue);
    });

    test('preserves unspecified fields', () {
      final copied = original.copyWith(displayName: 'New');
      expect(copied.uid, original.uid);
      expect(copied.phoneNumber, original.phoneNumber);
      expect(copied.avatarUrl, original.avatarUrl);
      expect(copied.email, original.email);
      expect(copied.createdAt, original.createdAt);
      expect(copied.fcmToken, original.fcmToken);
      expect(copied.streak, original.streak);
      expect(copied.isPremium, original.isPremium);
    });

    test('copyWith with no args returns equivalent user', () {
      final copied = original.copyWith();
      expect(copied.uid, original.uid);
      expect(copied.displayName, original.displayName);
      expect(copied.phoneNumber, original.phoneNumber);
      expect(copied.streak, original.streak);
    });
  });

  group('UserModel default constructor', () {
    test('default values', () {
      final user = UserModel(
        uid: 'u1',
        phoneNumber: '0912345678',
        displayName: 'Test',
        createdAt: DateTime(2025, 1, 1),
      );
      expect(user.streak, 0);
      expect(user.isPremium, isFalse);
      expect(user.avatarUrl, isNull);
      expect(user.email, isNull);
      expect(user.fcmToken, isNull);
      expect(user.premiumExpiresAt, isNull);
    });
  });
}
