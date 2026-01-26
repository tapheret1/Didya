import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/friend_avatar.dart';
import '../../../auth/data/auth_repository.dart';
import '../../../friend/data/friend_model.dart';
import '../../../friend/data/friend_repository.dart';
import '../../../user/data/user_repository.dart';
import '../../../../core/l10n/app_strings.dart';

/// Connect Friend Screen — Invite code based friend connection
/// Generates a 6-char code that friends can enter to connect
class ConnectFriendScreen extends ConsumerStatefulWidget {
  const ConnectFriendScreen({super.key});

  @override
  ConsumerState<ConnectFriendScreen> createState() =>
      _ConnectFriendScreenState();
}

class _ConnectFriendScreenState extends ConsumerState<ConnectFriendScreen> {
  AppStrings get s => S(ref);
  bool _linkCopied = false;
  String? _myInviteCode;
  bool _generatingCode = false;
  final _codeController = TextEditingController();
  bool _acceptingInvite = false;
  bool _codeGenAttempted = false;

  String get _userId => ref.read(currentUserIdProvider) ?? '';

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  /// Called from build() when profile is available and code hasn't been generated yet
  void _tryGenerateCode(String userName) {
    if (_codeGenAttempted || _myInviteCode != null) return;
    _codeGenAttempted = true;
    _generateInviteCode(userName);
  }

  Future<void> _generateInviteCode(String userName) async {
    if (_userId.isEmpty) return;
    setState(() => _generatingCode = true);
    try {
      final repo = ref.read(friendRepositoryProvider);
      final code = await repo.createInviteLink(
        senderUid: _userId,
        senderName: userName,
      );
      if (mounted) {
        setState(() {
          _myInviteCode = code;
          _generatingCode = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _generatingCode = false);
        AppSnackbar.showError(context, SG.createCodeError(e.toString()));
      }
    }
  }

  Future<void> _copyCode() async {
    if (_myInviteCode == null) return;
    await Clipboard.setData(ClipboardData(text: _myInviteCode!));
    if (!mounted) return;
    setState(() => _linkCopied = true);
    AppSnackbar.showSuccess(context, s.codeCopied);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _linkCopied = false);
    });
  }

  Future<void> _acceptInvite() async {
    final code = _codeController.text.trim().toUpperCase();
    if (code.length != 8) {
      AppSnackbar.showError(context, SG.codeMustBe8Chars);
      return;
    }
    if (_userId.isEmpty) return;

    setState(() => _acceptingInvite = true);

    try {
      final repo = ref.read(friendRepositoryProvider);
      final success = await repo.acceptFriend(
        code: code,
        myUid: _userId,
        myName:
            ref.read(currentUserProfileProvider).valueOrNull?.displayName ??
            'Didya User',
      );

      if (!mounted) return;

      if (success) {
        _codeController.clear();
        AppSnackbar.showSuccess(context, SG.friendAddedSuccess);
      } else {
        AppSnackbar.showError(context, SG.codeInvalidOrExpired);
      }
    } catch (e) {
      if (mounted) {
        AppSnackbar.showError(context, SG.genericError(e.toString()));
      }
    } finally {
      if (mounted) setState(() => _acceptingInvite = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final friendsAsync = ref.watch(friendsListProvider(_userId));
    final userProfile = ref.watch(currentUserProfileProvider).valueOrNull;

    // Generate invite code once profile is loaded
    if (userProfile != null) {
      _tryGenerateCode(userProfile.displayName);
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTitle(),
                    const SizedBox(height: 24),

                    // Section 1: Your invite code
                    _buildMyCodeCard(),

                    const SizedBox(height: 20),

                    // Section 2: Enter friend's code
                    _buildEnterCodeCard(),

                    const SizedBox(height: 32),

                    // Section 3: Friends list
                    _buildFriendsList(friendsAsync),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.arrow_back,
                color: Colors.white.withValues(alpha: 0.7),
              ),
            ),
          ),
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Text(
              SG.doneLabel,
              style: AppTypography.labelMedium.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTitle() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            TextSpan(
              children: [
                TextSpan(text: '${SG.connectTitle}\n'),
                TextSpan(
                  text: SG.connectSubtitle,
                  style: TextStyle(color: AppColors.primary),
                ),
                const TextSpan(text: ' ⚡️'),
              ],
            ),
            style: AppTypography.headlineLarge.copyWith(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              height: 1.1,
            ),
          ),
          SizedBox(height: 12),
          Text(
            SG.shareCodeInstructions,
            style: AppTypography.bodyLarge.copyWith(
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMyCodeCard() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary.withValues(alpha: 0.15),
            AppColors.gradientCoral.withValues(alpha: 0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
      ),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    s.yourInviteCode,
                    style: AppTypography.labelSmall.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            // Code display
            Center(
              child:
                  _generatingCode
                      ? const SizedBox(
                        height: 48,
                        child: Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primary,
                            strokeWidth: 2,
                          ),
                        ),
                      )
                      : Text(
                        _myInviteCode != null
                            ? _myInviteCode!.split('').join(' ')
                            : '- - - - - -',
                        style: AppTypography.displayLarge.copyWith(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 4,
                          fontFamily: 'monospace',
                        ),
                      ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                s.expiresIn7Days,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Copy button
            GestureDetector(
              onTap: _copyCode,
              child: Container(
                width: double.infinity,
                height: 48,
                decoration: BoxDecoration(
                  color:
                      _linkCopied
                          ? AppColors.success
                          : AppColors.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(24),
                  border:
                      _linkCopied
                          ? null
                          : Border.all(
                            color: AppColors.primary.withValues(alpha: 0.3),
                          ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _linkCopied ? Icons.check : Icons.content_copy,
                      color: _linkCopied ? Colors.white : AppColors.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _linkCopied ? s.codeCopiedShort : s.copyInviteCode,
                      style: AppTypography.labelLarge.copyWith(
                        color: _linkCopied ? Colors.white : AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEnterCodeCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.surfaceBorder.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.person_add_rounded,
                color: AppColors.primary,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                s.enterFriendCode,
                style: AppTypography.titleMedium.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Code input
          TextField(
            controller: _codeController,
            maxLength: 8,
            textCapitalization: TextCapitalization.characters,
            textAlign: TextAlign.center,
            style: AppTypography.headlineMedium.copyWith(
              fontFamily: 'monospace',
              fontWeight: FontWeight.bold,
              letterSpacing: 8,
            ),
            decoration: InputDecoration(
              hintText: '_ _ _ _ _ _ _ _',
              hintStyle: AppTypography.headlineMedium.copyWith(
                color: AppColors.textSecondary.withValues(alpha: 0.3),
                fontFamily: 'monospace',
                letterSpacing: 8,
              ),
              counterText: '',
              filled: true,
              fillColor: AppColors.background,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(
                  color: AppColors.surfaceBorder.withValues(alpha: 0.3),
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(
                  color: AppColors.surfaceBorder.withValues(alpha: 0.3),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(
                  color: AppColors.primary,
                  width: 2,
                ),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 16,
              ),
            ),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9]')),
              UpperCaseTextFormatter(),
            ],
          ),
          const SizedBox(height: 16),
          // Accept button
          GestureDetector(
            onTap: _acceptingInvite ? null : _acceptInvite,
            child: Container(
              width: double.infinity,
              height: 48,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Center(
                child:
                    _acceptingInvite
                        ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                        : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.handshake_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              s.addFriend,
                              style: AppTypography.labelLarge.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFriendsList(AsyncValue<List<FriendModel>> friendsAsync) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            s.currentFriends,
            style: AppTypography.titleMedium.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 16),
        friendsAsync.when(
          loading:
              () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: CircularProgressIndicator(
                    color: AppColors.primary,
                    strokeWidth: 2,
                  ),
                ),
              ),
          error:
              (e, _) => Text(
                s.loadFriendsError,
                style: TextStyle(color: AppColors.textSecondary),
              ),
          data: (friends) {
            if (friends.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.surfaceBorder.withValues(alpha: 0.3),
                  ),
                ),
                child: Center(
                  child: Column(
                    children: [
                      Icon(
                        Icons.people_outline_rounded,
                        color: AppColors.textSecondary,
                        size: 40,
                      ),
                      SizedBox(height: 12),
                      Text(
                        s.noFriendsYet,
                        style: AppTypography.bodyMedium.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        SG.shareCodeAbove,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }
            return Column(
              children:
                  friends.map((friend) => _buildFriendItem(friend)).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildFriendItem(FriendModel friend) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(12, 12, 16, 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.surfaceBorder.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          // Avatar
          FriendAvatar(
            name: friend.friendName,
            avatarUrl: friend.avatarUrl,
            radius: 24,
            showBorder: false,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  friend.friendName,
                  style: AppTypography.labelLarge.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  s.connected,
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.success,
                  ),
                ),
              ],
            ),
          ),
          // Remove friend
          GestureDetector(
            onTap: () => _showRemoveFriendDialog(friend),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.more_horiz,
                color: AppColors.textSecondary,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showRemoveFriendDialog(FriendModel friend) {
    showDialog(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            backgroundColor: AppColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: Text(
              s.removeFriend,
              style: AppTypography.titleLarge.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            content: Text(
              SG.unfriendConfirm(friend.friendName),
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: Text(
                  s.close,
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
              TextButton(
                onPressed: () async {
                  Navigator.pop(dialogContext);
                  try {
                    final repo = ref.read(friendRepositoryProvider);
                    if (kDebugMode) {
                      debugPrint(
                        '🗑️ Removing friend: $_userId -> ${friend.friendUid}',
                      );
                    }
                    await repo.removeFriend(
                      _userId,
                      friend.friendUid,
                      myName:
                          ref
                              .read(currentUserProfileProvider)
                              .valueOrNull
                              ?.displayName,
                    );
                    if (mounted) {
                      AppSnackbar.showSuccess(
                        context,
                        SG.unfriendDone(friend.friendName),
                      );
                    }
                  } catch (e) {
                    if (kDebugMode) debugPrint('❌ Remove friend error: $e');
                    if (mounted) {
                      AppSnackbar.showError(
                        context,
                        SG.cantRemoveFriend(e.toString()),
                      );
                    }
                  }
                },
                child: Text(
                  s.removeBtn,
                  style: TextStyle(color: AppColors.urgent),
                ),
              ),
            ],
          ),
    );
  }
}

/// Formatter that converts input to uppercase
class UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return TextEditingValue(
      text: newValue.text.toUpperCase(),
      selection: newValue.selection,
    );
  }
}
