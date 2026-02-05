import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:video_thumbnail/video_thumbnail.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../task/data/task_model.dart';
import 'home_shared.dart';

/// Cache thumbnails to avoid regenerating on every rebuild.
final Map<String, Uint8List?> _thumbCache = {};

Future<Uint8List?> _generateVideoThumbnail(String videoUrl) async {
  if (_thumbCache.containsKey(videoUrl)) return _thumbCache[videoUrl];
  try {
    final uint8list = await VideoThumbnail.thumbnailData(
      video: videoUrl,
      imageFormat: ImageFormat.JPEG,
      maxWidth: 200,
      quality: 50,
    );
    _thumbCache[videoUrl] = uint8list;
    return uint8list;
  } catch (e) {
    if (kDebugMode) debugPrint('⚠️ Thumbnail generation failed: $e');
    _thumbCache[videoUrl] = null;
    return null;
  }
}

// ═══════════════════════════════════════════════════════════
//  PROOF TILE — Horizontal card showing completed task proof
// ═══════════════════════════════════════════════════════════
class ProofTile extends StatelessWidget {
  final TaskModel task;
  final Map<String, String?> friendAvatarMap;

  const ProofTile({
    super.key,
    required this.task,
    required this.friendAvatarMap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        // Read from publicProfiles instead of users (PII-safe + rules allow it)
        String? avatarUrl;
        try {
          final userDoc =
              await FirebaseFirestore.instance
                  .collection('publicProfiles')
                  .doc(task.recipientId)
                  .get();
          avatarUrl = userDoc.data()?['avatarUrl'] as String?;
        } catch (_) {}
        if (!context.mounted) return;
        context.push(
          '/view-proof',
          extra: {
            'recipientName': task.recipientName,
            'taskContent': task.content,
            'proofPhotoUrl': task.proof?.photoUrl ?? '',
            'taskId': task.id,
            'recipientAvatar': avatarUrl,
            'isVideoProof': task.isVideoProof,
            'completedAt': task.proof?.capturedAt,
          },
        );
      },
      child: Container(
        width: 140,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(15),
              ),
              child: SizedBox(
                width: double.infinity,
                height: 95,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _ProofPreview(task: task),
                    Positioned(
                      top: 6,
                      right: 6,
                      child: Container(
                        width: 20,
                        height: 20,
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Color(0xFF2ECC71), Color(0xFF4ECDC4)],
                          ),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          size: 12,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.content,
                    style: AppTypography.bodySmall.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      HomeAvatar(
                        name: task.recipientName,
                        size: 14,
                        avatarUrl: friendAvatarMap[task.recipientId],
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          task.recipientName,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textTertiary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Detect video URL (.mp4) and show thumbnail with play overlay; otherwise load image
class _ProofPreview extends StatelessWidget {
  final TaskModel task;

  const _ProofPreview({required this.task});

  @override
  Widget build(BuildContext context) {
    final url = task.proof?.photoUrl;
    if (url == null) return const _ProofPlaceholder();

    // Check if video proof
    final path = Uri.tryParse(url)?.path ?? '';
    final isVideo = task.isVideoProof || path.toLowerCase().endsWith('.mp4');

    if (isVideo) {
      return FutureBuilder<Uint8List?>(
        future: _generateVideoThumbnail(url),
        builder: (context, snapshot) {
          return Stack(
            fit: StackFit.expand,
            children: [
              // Background: thumbnail or gradient
              if (snapshot.hasData && snapshot.data != null)
                Image.memory(snapshot.data!, fit: BoxFit.cover)
              else
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFF6C5CE7).withValues(alpha: 0.15),
                        const Color(0xFF4ECDC4).withValues(alpha: 0.08),
                      ],
                    ),
                  ),
                ),
              // Play icon overlay
              Center(
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.black.withValues(alpha: 0.45),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.6),
                      width: 1.5,
                    ),
                  ),
                  child: Icon(
                    Icons.play_arrow_rounded,
                    color: Colors.white.withValues(alpha: 0.9),
                    size: 20,
                  ),
                ),
              ),
            ],
          );
        },
      );
    }

    return Image.network(
      url,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => const _ProofPlaceholder(),
    );
  }
}

class _ProofPlaceholder extends StatelessWidget {
  const _ProofPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF2ECC71).withValues(alpha: 0.08),
            const Color(0xFF4ECDC4).withValues(alpha: 0.04),
          ],
        ),
      ),
      child: Center(
        child: Icon(
          Icons.camera_alt_rounded,
          color: const Color(0xFF2ECC71).withValues(alpha: 0.3),
          size: 28,
        ),
      ),
    );
  }
}
