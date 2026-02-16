import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../auth/data/auth_repository.dart';
import '../../../user/data/user_repository.dart';
import '../../../../core/l10n/app_strings.dart';

/// Edit Profile Screen
class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  AppStrings get s => S(ref);
  final _nameController = TextEditingController();
  bool _saving = false;
  bool _nameChanged = false;
  File? _pickedImage;
  bool _uploadingAvatar = false;

  @override
  void initState() {
    super.initState();
    final profile = ref.read(currentUserProfileProvider).valueOrNull;
    _nameController.text = profile?.displayName ?? '';
    _nameController.addListener(_onNameChanged);
  }

  void _onNameChanged() {
    final original =
        ref.read(currentUserProfileProvider).valueOrNull?.displayName ?? '';
    final changed = _nameController.text.trim() != original;
    if (changed != _nameChanged) {
      setState(() => _nameChanged = changed);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  // ── Pick image from gallery or camera ──
  Future<void> _pickAvatar() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder:
          (ctx) => SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    s.chooseAvatar,
                    style: AppTypography.titleMedium.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.camera_alt_rounded,
                        color: AppColors.primary,
                      ),
                    ),
                    title: Text(
                      s.takePhoto,
                      style: AppTypography.bodyLarge.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                    onTap: () => Navigator.pop(ctx, ImageSource.camera),
                  ),
                  ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF6C5CE7).withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.photo_library_rounded,
                        color: Color(0xFF6C5CE7),
                      ),
                    ),
                    title: Text(
                      s.gallery,
                      style: AppTypography.bodyLarge.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                    onTap: () => Navigator.pop(ctx, ImageSource.gallery),
                  ),
                ],
              ),
            ),
          ),
    );

    if (source == null) return;

    final picker = ImagePicker();
    final xFile = await picker.pickImage(
      source: source,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 80,
    );
    if (xFile == null) return;

    setState(() {
      _pickedImage = File(xFile.path);
      _uploadingAvatar = false;
    });
  }

  // ── Upload avatar to Firebase Storage + update Firestore ──
  Future<String?> _uploadAvatar(String uid) async {
    if (_pickedImage == null) return null;

    setState(() => _uploadingAvatar = true);

    try {
      final ext = _pickedImage!.path.split('.').last;
      final ref = FirebaseStorage.instance
          .ref()
          .child('avatars')
          .child(uid)
          .child('avatar_${DateTime.now().millisecondsSinceEpoch}.$ext');

      final uploadTask = ref.putFile(
        _pickedImage!,
        SettableMetadata(contentType: 'image/$ext'),
      );

      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();
      if (kDebugMode) debugPrint('Avatar uploaded: $downloadUrl');
      return downloadUrl;
    } catch (e) {
      if (kDebugMode) debugPrint('Avatar upload error: $e');
      if (mounted) {
        AppSnackbar.showError(context, SG.uploadAvatarFailed(e.toString()));
      }
      return null;
    } finally {
      if (mounted) {
        setState(() => _uploadingAvatar = false);
      }
    }
  }

  Future<void> _saveProfile() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      AppSnackbar.showWarning(context, SG.nameCantBeEmpty);
      return;
    }
    if (name.length < 2) {
      AppSnackbar.showWarning(context, SG.nameMin2Chars);
      return;
    }

    setState(() => _saving = true);
    try {
      final uid = ref.read(currentUserIdProvider);
      if (uid == null) return;

      final updates = <String, dynamic>{'displayName': name};

      // Upload avatar if changed
      if (_pickedImage != null) {
        final avatarUrl = await _uploadAvatar(uid);
        if (avatarUrl != null) {
          updates['avatarUrl'] = avatarUrl;
        }
      }

      await ref.read(userRepositoryProvider).updateUserFields(uid, updates);

      if (mounted) {
        AppSnackbar.showSuccess(context, s.profileUpdated);
        setState(() {
          _nameChanged = false;
          _pickedImage = null;
          _saving = false;
        });
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        AppSnackbar.showError(context, SG.genericError(e.toString()));
      }
    }
  }

  bool get _hasChanges => _nameChanged || _pickedImage != null;

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(currentUserProfileProvider).valueOrNull;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          s.editProfileTitle,
          style: AppTypography.titleMedium.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          children: [
            const SizedBox(height: 20),
            // Avatar with change button
            GestureDetector(
              onTap: _saving ? null : _pickAvatar,
              child: Stack(
                children: [
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: AppColors.logoGradient,
                    ),
                    child: Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.background,
                        border: Border.all(
                          color: AppColors.background,
                          width: 3,
                        ),
                      ),
                      child: ClipOval(
                        child:
                            _pickedImage != null
                                ? Image.file(
                                  _pickedImage!,
                                  fit: BoxFit.cover,
                                  width: 120,
                                  height: 120,
                                )
                                : profile?.avatarUrl != null
                                ? Image.network(
                                  profile!.avatarUrl!,
                                  fit: BoxFit.cover,
                                  width: 120,
                                  height: 120,
                                  errorBuilder:
                                      (_, __, ___) => _defaultAvatar(),
                                )
                                : _defaultAvatar(),
                      ),
                    ),
                  ),
                  // Camera icon overlay
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.background,
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.4),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.camera_alt_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ),
                  // Upload progress overlay
                  if (_uploadingAvatar)
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.black.withValues(alpha: 0.5),
                        ),
                        child: const Center(
                          child: CircularProgressIndicator(
                            strokeWidth: 3,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(height: 8),
            Text(
              s.tapToChangeAvatar,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            SizedBox(height: 40),
            // Name field
            _buildTextField(
              label: s.displayName,
              controller: _nameController,
              icon: Icons.person_rounded,
              hint: s.enterYourName,
            ),
            SizedBox(height: 16),
            // Phone (read-only)
            _buildReadOnlyField(
              label: s.phoneNumber,
              value: profile?.phoneNumber ?? SG.notAvailable,
              icon: Icons.phone_rounded,
            ),
            SizedBox(height: 16),
            // Email (read-only)
            _buildReadOnlyField(
              label: 'Email',
              value: profile?.email ?? SG.notAvailable,
              icon: Icons.email_rounded,
            ),
            const SizedBox(height: 40),
            // Save button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _hasChanges && !_saving ? _saveProfile : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      _hasChanges ? AppColors.primary : AppColors.surface,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: _hasChanges ? 4 : 0,
                ),
                child:
                    _saving
                        ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                        : Text(
                          s.saveChanges,
                          style: AppTypography.titleMedium.copyWith(
                            fontWeight: FontWeight.bold,
                            color:
                                _hasChanges
                                    ? Colors.white
                                    : AppColors.textSecondary,
                          ),
                        ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _defaultAvatar() {
    return Container(
      color: AppColors.surface,
      child: const Icon(
        Icons.person_rounded,
        size: 56,
        color: AppColors.textSecondary,
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    String? hint,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.labelMedium.copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
          ),
          child: TextField(
            controller: controller,
            style: AppTypography.bodyLarge.copyWith(
              color: AppColors.textPrimary,
            ),
            decoration: InputDecoration(
              prefixIcon: Icon(icon, color: AppColors.primary, size: 22),
              hintText: hint,
              hintStyle: AppTypography.bodyMedium.copyWith(
                color: AppColors.textSecondary.withValues(alpha: 0.5),
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 16,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildReadOnlyField({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.labelMedium.copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            color: AppColors.surface.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
          ),
          child: Row(
            children: [
              Icon(icon, color: AppColors.textSecondary, size: 22),
              const SizedBox(width: 12),
              Text(
                value,
                style: AppTypography.bodyLarge.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const Spacer(),
              Icon(
                Icons.lock_rounded,
                color: AppColors.textSecondary.withValues(alpha: 0.4),
                size: 16,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
