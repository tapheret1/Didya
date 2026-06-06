import 'package:flutter_test/flutter_test.dart';
import 'package:didya/features/task/data/task_model.dart';
import 'package:didya/features/friend/data/friend_model.dart';
import 'package:didya/features/widget/domain/widget_state_engine.dart';
import 'package:didya/core/utils/password_validator.dart';
import 'package:didya/core/providers/seasonal_theme_provider.dart';

/// Smoke test: verifies that key app modules compile and basic logic works.
/// Full widget tests require Firebase mock setup (see test/features/).
void main() {
  test('Core modules compile and basic logic works', () {
    // Verify models
    final task = TaskModel(
      id: 'test',
      senderId: 's',
      senderName: 'Sender',
      recipientId: 'r',
      recipientName: 'Recipient',
      content: 'Do something',
      createdAt: DateTime.now(),
    );
    expect(task.id, 'test');
    expect(task.status, TaskStatus.pending);

    // Verify friend model
    final friend = FriendModel(
      friendUid: 'uid',
      displayName: 'Friend',
      addedAt: DateTime.now(),
    );
    expect(friend.friendName, 'Friend');

    // Verify widget state engine
    final payload = WidgetStateEngine.compute(tasks: [], now: DateTime.now());
    expect(payload.state, DidyaWidgetState.idle);

    // Verify password validator
    expect(PasswordValidator.isValid('Abcdefg1!'), isTrue);
    expect(PasswordValidator.isValid('weak'), isFalse);

    // Verify seasonal theme
    expect(SeasonalTheme.defaultTheme.id, 'default');
  });
}
