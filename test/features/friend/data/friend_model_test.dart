import 'package:flutter_test/flutter_test.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:didya/features/friend/data/friend_model.dart';

void main() {
  group('FriendModel', () {
    test('fromMap parses all fields correctly', () {
      final addedAt = DateTime(2025, 3, 10);
      final map = {
        'friendUid': 'uid123',
        'displayName': 'Alice',
        'avatarUrl': 'https://avatar.com/alice.jpg',
        'addedAt': Timestamp.fromDate(addedAt),
      };
      final friend = FriendModel.fromMap(map, id: 'uid123');
      expect(friend.friendUid, 'uid123');
      expect(friend.displayName, 'Alice');
      expect(friend.avatarUrl, 'https://avatar.com/alice.jpg');
      expect(friend.addedAt, addedAt);
    });

    test('fromMap uses id parameter over data', () {
      final friend = FriendModel.fromMap({
        'friendUid': 'data_uid',
        'displayName': 'A',
        'addedAt': DateTime.now(),
      }, id: 'param_uid');
      expect(friend.friendUid, 'param_uid');
    });

    test('fromMap uses defaults for missing fields', () {
      final friend = FriendModel.fromMap({});
      expect(friend.friendUid, '');
      expect(friend.displayName, '');
      expect(friend.avatarUrl, isNull);
    });

    test('backward-compatible getters', () {
      final friend = FriendModel(
        friendUid: 'uid',
        displayName: 'Bob',
        avatarUrl: 'avatar.png',
        addedAt: DateTime(2025, 1, 1),
      );
      expect(friend.friendName, 'Bob');
      expect(friend.friendAvatar, 'avatar.png');
    });

    test('toMap produces correct output', () {
      final addedAt = DateTime(2025, 5, 20);
      final friend = FriendModel(
        friendUid: 'uid1',
        displayName: 'Charlie',
        avatarUrl: 'avatar.png',
        addedAt: addedAt,
      );
      final map = friend.toMap();
      expect(map['friendUid'], 'uid1');
      expect(map['displayName'], 'Charlie');
      expect(map['avatarUrl'], 'avatar.png');
      expect(map['addedAt'], isA<Timestamp>());
      expect((map['addedAt'] as Timestamp).toDate(), addedAt);
    });

    test('toMap handles null avatarUrl', () {
      final friend = FriendModel(
        friendUid: 'uid1',
        displayName: 'D',
        addedAt: DateTime(2025, 1, 1),
      );
      final map = friend.toMap();
      expect(map['avatarUrl'], isNull);
    });

    test('roundtrip fromMap ↔ toMap preserves data', () {
      final addedAt = DateTime(2025, 8, 1);
      final original = FriendModel(
        friendUid: 'roundtrip',
        displayName: 'Eve',
        avatarUrl: 'eve.jpg',
        addedAt: addedAt,
      );
      final map = original.toMap();
      final restored = FriendModel.fromMap(map, id: 'roundtrip');
      expect(restored.friendUid, original.friendUid);
      expect(restored.displayName, original.displayName);
      expect(restored.avatarUrl, original.avatarUrl);
      expect(restored.addedAt, original.addedAt);
    });
  });

  group('InviteModel', () {
    test('fromMap parses all fields correctly', () {
      final created = DateTime(2025, 6, 1);
      final expires = DateTime(2025, 6, 8);
      final map = {
        'code': 'ABC12345',
        'senderUid': 'sender1',
        'senderName': 'Alice',
        'createdAt': Timestamp.fromDate(created),
        'expiresAt': Timestamp.fromDate(expires),
        'usedBy': 'user2',
      };
      final invite = InviteModel.fromMap(map, code: 'ABC12345');
      expect(invite.code, 'ABC12345');
      expect(invite.senderUid, 'sender1');
      expect(invite.senderName, 'Alice');
      expect(invite.createdAt, created);
      expect(invite.expiresAt, expires);
      expect(invite.usedBy, 'user2');
    });

    test('fromMap uses code parameter over data', () {
      final invite = InviteModel.fromMap({
        'code': 'data_code',
        'senderUid': 's',
        'senderName': 'S',
        'createdAt': DateTime.now(),
        'expiresAt': DateTime.now().add(const Duration(days: 7)),
      }, code: 'param_code');
      expect(invite.code, 'param_code');
    });

    test('isExpired returns true for past dates', () {
      final invite = InviteModel(
        code: 'EXP',
        senderUid: 's',
        senderName: 'S',
        createdAt: DateTime(2020, 1, 1),
        expiresAt: DateTime(2020, 1, 8),
      );
      expect(invite.isExpired, isTrue);
    });

    test('isExpired returns false for future dates', () {
      final invite = InviteModel(
        code: 'VALID',
        senderUid: 's',
        senderName: 'S',
        createdAt: DateTime.now(),
        expiresAt: DateTime.now().add(const Duration(days: 7)),
      );
      expect(invite.isExpired, isFalse);
    });

    test('isUsed returns true when usedBy is set', () {
      final invite = InviteModel(
        code: 'USED',
        senderUid: 's',
        senderName: 'S',
        createdAt: DateTime.now(),
        expiresAt: DateTime.now().add(const Duration(days: 7)),
        usedBy: 'someone',
      );
      expect(invite.isUsed, isTrue);
    });

    test('isUsed returns false when usedBy is null', () {
      final invite = InviteModel(
        code: 'UNUSED',
        senderUid: 's',
        senderName: 'S',
        createdAt: DateTime.now(),
        expiresAt: DateTime.now().add(const Duration(days: 7)),
      );
      expect(invite.isUsed, isFalse);
    });

    test('toMap produces correct output', () {
      final created = DateTime(2025, 6, 1);
      final expires = DateTime(2025, 6, 8);
      final invite = InviteModel(
        code: 'XYZ',
        senderUid: 'sender1',
        senderName: 'Alice',
        createdAt: created,
        expiresAt: expires,
        usedBy: 'user2',
      );
      final map = invite.toMap();
      expect(map['code'], 'XYZ');
      expect(map['senderUid'], 'sender1');
      expect(map['senderName'], 'Alice');
      expect(map['usedBy'], 'user2');
    });

    test('roundtrip fromMap ↔ toMap preserves data', () {
      final created = DateTime(2025, 6, 1);
      final expires = DateTime(2025, 6, 8);
      final original = InviteModel(
        code: 'ROUND',
        senderUid: 'sender1',
        senderName: 'Alice',
        createdAt: created,
        expiresAt: expires,
      );
      final map = original.toMap();
      final restored = InviteModel.fromMap(map, code: 'ROUND');
      expect(restored.code, original.code);
      expect(restored.senderUid, original.senderUid);
      expect(restored.senderName, original.senderName);
      expect(restored.createdAt, original.createdAt);
      expect(restored.expiresAt, original.expiresAt);
      expect(restored.usedBy, original.usedBy);
    });
  });
}
