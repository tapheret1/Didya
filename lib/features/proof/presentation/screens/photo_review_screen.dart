import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/l10n/app_strings.dart';

/// Photo Review Screen - Xem lại ảnh bằng chứng + Reactions
/// Reference: design_by_googlestich/xem_lại_ảnh_bằng_chứng
class PhotoReviewScreen extends StatefulWidget {
  final String? imagePath;
  final String taskTitle;
  final int currentIndex;
  final int totalPhotos;

  const PhotoReviewScreen({
    super.key,
    this.imagePath,
    this.taskTitle = 'Uống nước đi!',
    this.currentIndex = 2,
    this.totalPhotos = 3,
  });

  @override
  State<PhotoReviewScreen> createState() => _PhotoReviewScreenState();
}

class _PhotoReviewScreenState extends State<PhotoReviewScreen>
    with TickerProviderStateMixin {
  String? _selectedReaction;
  late final Map<String, AnimationController> _animControllers;

  static const _reactions = ['❤️', '😍', '😂', '👏', '🔥'];

  @override
  void initState() {
    super.initState();
    _animControllers = {
      for (final emoji in _reactions)
        emoji: AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 300),
        ),
    };
  }

  @override
  void dispose() {
    for (final c in _animControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _onReaction(String emoji) {
    setState(() => _selectedReaction = emoji);
    _animControllers[emoji]!.forward(from: 0);
    AppSnackbar.showSuccess(context, SG.sentReactionLabel(emoji));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          _buildPhotoBackground(),
          SafeArea(
            child: Column(
              children: [
                _buildHeader(context),
                const Spacer(),
                _buildTaskBadge(),
                const SizedBox(height: 16),
                _buildReactions(),
                const Spacer(),
                _buildBottomActions(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotoBackground() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.teal.shade700, Colors.teal.shade800],
        ),
      ),
      child: Center(
        child:
            widget.imagePath != null
                ? Image.asset(widget.imagePath!, fit: BoxFit.cover)
                : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.local_drink,
                      color: Colors.white.withValues(alpha: 0.3),
                      size: 120,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      '(Photo Preview)',
                      style: TextStyle(color: Colors.white38),
                    ),
                  ],
                ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () => context.pop(),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.5),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.close, color: Colors.white, size: 20),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              '${widget.currentIndex}/${widget.totalPhotos}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskBadge() {
    return Align(
      alignment: Alignment.centerRight,
      child: Padding(
        padding: const EdgeInsets.only(right: 16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.water_drop,
                  color: AppColors.textOnPrimary,
                  size: 16,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                widget.taskTitle,
                style: const TextStyle(
                  color: AppColors.textOnPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Floating reaction emoji bar
  Widget _buildReactions() {
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(28),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children:
              _reactions.map((emoji) {
                final isSelected = emoji == _selectedReaction;
                return GestureDetector(
                  onTap: () => _onReaction(emoji),
                  child: AnimatedBuilder(
                    animation: _animControllers[emoji]!,
                    builder: (context, child) {
                      final scale =
                          1.0 + (_animControllers[emoji]!.value * 0.4);
                      return Transform.scale(
                        scale: isSelected ? scale : 1.0,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration:
                              isSelected
                                  ? BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(16),
                                  )
                                  : null,
                          child: Text(
                            emoji,
                            style: TextStyle(fontSize: isSelected ? 28 : 24),
                          ),
                        ),
                      );
                    },
                  ),
                );
              }).toList(),
        ),
      ),
    );
  }

  Widget _buildBottomActions(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(24),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => context.pop(),
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.refresh, color: Colors.white, size: 20),
                        SizedBox(width: 8),
                        Text(
                          SG.retake,
                          style: TextStyle(color: Colors.white, fontSize: 16),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: GestureDetector(
                  onTap: () => context.go('/proof-success'),
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          SG.sendProof,
                          style: TextStyle(
                            color: AppColors.textOnPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(width: 8),
                        Icon(
                          Icons.send,
                          color: AppColors.textOnPrimary,
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          Text(
            SG.photoSharedWithGroup,
            style: TextStyle(color: Colors.white54, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
