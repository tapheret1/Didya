import 'dart:math';
import 'dart:ui';
import 'package:video_player/video_player.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/providers/premium_provider.dart';
import '../../../auth/data/auth_repository.dart';
import '../../../task/data/task_repository.dart';
import '../../../../core/l10n/app_strings.dart';

/// View Proof Screen — Locket-style frame with immersive photo display
/// Photo sits in the same rounded rectangle frame as the camera.
/// UI overlays on the photo with glassmorphic styling.
class ViewProofScreen extends ConsumerStatefulWidget {
  final String recipientName;
  final String taskContent;
  final String proofPhotoUrl;
  final String? taskId;
  final String? recipientAvatar;
  final bool isVideoProof;
  final DateTime? completedAt;

  const ViewProofScreen({
    super.key,
    this.recipientName = 'Linh',
    this.taskContent = 'Uống thuốc nhé!',
    this.proofPhotoUrl =
        'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=800&q=90',
    this.taskId,
    this.recipientAvatar,
    this.isVideoProof = false,
    this.completedAt,
  });

  @override
  ConsumerState<ViewProofScreen> createState() => _ViewProofScreenState();
}

class _ViewProofScreenState extends ConsumerState<ViewProofScreen>
    with TickerProviderStateMixin {
  AppStrings get s => S(ref);
  int? _selectedIdx;
  int _starRating = 0;
  bool _showReviewField = false;
  final _reviewController = TextEditingController();
  final List<_Particle> _particles = [];
  final _rng = Random();

  // Video player
  VideoPlayerController? _videoCtl;
  bool _isVideoPlaying = false;
  bool _isVideoReady = false;
  late final bool _isVideo;

  late final AnimationController _flashCtl;
  late final AnimationController _bounceCtl;

  static final _reactions = [
    _Reaction(SG.reactionLove, Icons.favorite_rounded, [
      Color(0xFFFF4757),
      Color(0xFFFF6B81),
    ]),
    _Reaction('Wow', Icons.auto_awesome_rounded, [
      Color(0xFFFF9F43),
      Color(0xFFFFBE76),
    ]),
    _Reaction('Cool', Icons.thumb_up_rounded, [
      Color(0xFF5C6BC0),
      Color(0xFF74B9FF),
    ]),
    _Reaction('Fire', Icons.local_fire_department_rounded, [
      Color(0xFFE17055),
      Color(0xFFFAB1A0),
    ]),
    _Reaction('Star', Icons.star_rounded, [
      Color(0xFFFFC312),
      Color(0xFFF79F1F),
    ]),
  ];

  static const _avatarGradients = [
    [Color(0xFFFF6B9D), Color(0xFFC44569)],
    [Color(0xFF6C5CE7), Color(0xFFA29BFE)],
    [Color(0xFF00B894), Color(0xFF55EFC4)],
    [Color(0xFFFF7675), Color(0xFFD63031)],
    [Color(0xFF0984E3), Color(0xFF74B9FF)],
    [Color(0xFFFD79A8), Color(0xFFE84393)],
  ];

  List<Color> get _grad =>
      _avatarGradients[widget.recipientName.hashCode.abs() %
          _avatarGradients.length];

  @override
  void initState() {
    super.initState();
    _flashCtl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _bounceCtl = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 500),
    );

    // Initialize video player if video proof
    // Fallback: detect video from URL extension for old tasks where isVideoProof wasn't set
    _isVideo = widget.isVideoProof || _looksLikeVideoUrl(widget.proofPhotoUrl);
    if (_isVideo) {
      _videoCtl = VideoPlayerController.networkUrl(
          Uri.parse(widget.proofPhotoUrl),
        )
        ..initialize().then((_) {
          if (mounted) setState(() => _isVideoReady = true);
        });
      _videoCtl!.setLooping(true);
    }
  }

  @override
  void dispose() {
    _videoCtl?.dispose();
    _flashCtl.dispose();
    _bounceCtl.dispose();
    _reviewController.dispose();
    for (final p in _particles) {
      p.ctl.dispose();
    }
    super.dispose();
  }

  /// Check if a Firebase Storage URL looks like a video (mp4 extension before query params)
  static bool _looksLikeVideoUrl(String url) {
    final path = Uri.tryParse(url)?.path ?? '';
    return path.toLowerCase().endsWith('.mp4');
  }

  Color _reactionColor(int i) => _reactions[i].gradient[0];

  Widget _buildVideoPlayer() {
    if (!_isVideoReady || _videoCtl == null) {
      return Container(
        color: const Color(0xFF1A1A2E),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 40,
                height: 40,
                child: CircularProgressIndicator(
                  color: AppColors.primary,
                  strokeWidth: 3,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                s.uploading,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.5),
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: () {
        setState(() {
          if (_videoCtl!.value.isPlaying) {
            _videoCtl!.pause();
            _isVideoPlaying = false;
          } else {
            _videoCtl!.play();
            _isVideoPlaying = true;
          }
        });
      },
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Video
          FittedBox(
            fit: BoxFit.cover,
            child: SizedBox(
              width: _videoCtl!.value.size.width,
              height: _videoCtl!.value.size.height,
              child: VideoPlayer(_videoCtl!),
            ),
          ),
          // Play/pause overlay
          AnimatedOpacity(
            opacity: _isVideoPlaying ? 0.0 : 1.0,
            duration: const Duration(milliseconds: 300),
            child: Container(
              color: Colors.black.withValues(alpha: 0.3),
              child: Center(
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.15),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.3),
                      width: 2,
                    ),
                  ),
                  child: Icon(
                    Icons.play_arrow_rounded,
                    color: Colors.white,
                    size: 36,
                  ),
                ),
              ),
            ),
          ),
          // Progress bar at bottom
          if (_isVideoPlaying)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: VideoProgressIndicator(
                _videoCtl!,
                allowScrubbing: true,
                colors: VideoProgressColors(
                  playedColor: AppColors.primary,
                  bufferedColor: AppColors.primary.withValues(alpha: 0.3),
                  backgroundColor: Colors.white.withValues(alpha: 0.1),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 0),
              ),
            ),
        ],
      ),
    );
  }

  void _onReaction(int idx) {
    HapticFeedback.heavyImpact();
    setState(() => _selectedIdx = idx);
    _flashCtl.forward(from: 0);

    // Save reaction to Firestore and send notification
    if (widget.taskId != null) {
      final reactionLabel = _reactions[idx].label;
      final user = ref.read(currentUserProvider);
      final userId = ref.read(currentUserIdProvider);
      ref
          .read(taskRepositoryProvider)
          .addReaction(
            widget.taskId!,
            reactionLabel,
            reactorName: user?.displayName ?? SG.friends,
            reactorId: userId ?? '',
          )
          .then((_) {
            if (mounted) {
              AppSnackbar.showSuccess(
                context,
                SG.sentReactionMsg(reactionLabel),
              );
            }
          })
          .catchError((e) {
            if (mounted) {
              AppSnackbar.showError(context, SG.sendReactionFailed());
            }
          });
    }
    _bounceCtl.forward(from: 0);
    final color = _reactionColor(idx);
    final icon = _reactions[idx].icon;

    // Burst
    for (int i = 0; i < 12; i++) {
      final a = (i / 12) * 2 * pi + _rng.nextDouble() * 0.4;
      final s = 0.5 + _rng.nextDouble() * 0.7;
      _spawn(
        color: color,
        icon: icon,
        type: _PType.burst,
        ms: 1200 + _rng.nextInt(600),
        sx: 0.5,
        sy: 0.9,
        vx: cos(a) * s * 200,
        vy: sin(a) * s * -260,
        g: 180 + _rng.nextDouble() * 120,
        sz: 16 + _rng.nextDouble() * 10,
        rot: (_rng.nextDouble() - 0.5) * 8,
        delay: i * 20,
      );
    }
    // Rise
    for (int i = 0; i < 6; i++) {
      _spawn(
        color: color,
        icon: icon,
        type: _PType.rise,
        ms: 2200 + _rng.nextInt(800),
        sx: 0.1 + _rng.nextDouble() * 0.8,
        sy: 0.9,
        vx: (_rng.nextDouble() - 0.5) * 50,
        vy: -180 - _rng.nextDouble() * 200,
        g: -15,
        sz: 12 + _rng.nextDouble() * 12,
        rot: (_rng.nextDouble() - 0.5) * 5,
        delay: 80 + i * 60,
      );
    }
    // Sparkle
    for (int i = 0; i < 16; i++) {
      final a = _rng.nextDouble() * 2 * pi;
      final s = 0.4 + _rng.nextDouble() * 0.5;
      _spawn(
        color: color.withValues(alpha: 0.8),
        icon: null,
        type: _PType.sparkle,
        ms: 500 + _rng.nextInt(350),
        sx: 0.5,
        sy: 0.9,
        vx: cos(a) * s * 260,
        vy: sin(a) * s * -300,
        g: 100 + _rng.nextDouble() * 200,
        sz: 3 + _rng.nextDouble() * 4,
        rot: 0,
        delay: i * 10,
      );
    }
  }

  void _spawn({
    required Color color,
    IconData? icon,
    required _PType type,
    required int ms,
    required double sx,
    required double sy,
    required double vx,
    required double vy,
    required double g,
    required double sz,
    required double rot,
    required int delay,
  }) {
    final c = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: ms),
    );
    final p = _Particle(
      color: color,
      icon: icon,
      ctl: c,
      type: type,
      sx: sx,
      sy: sy,
      vx: vx,
      vy: vy,
      g: g,
      sz: sz,
      rot: rot,
      delay: Duration(milliseconds: delay),
    );
    setState(() => _particles.add(p));
    Future.delayed(p.delay, () {
      if (mounted) {
        c.forward().then((_) {
          if (mounted) {
            setState(() => _particles.remove(p));
            c.dispose();
          }
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final pad = mq.padding;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // ═══ Main layout ═══
          Column(
            children: [
              SizedBox(height: pad.top + 12),

              // ── Top row: back + status badge ──
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _glassButton(
                      Icons.arrow_back_ios_new_rounded,
                      () => context.pop(),
                    ),
                    // Status badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            s.completed,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // ── Sender info ──
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Avatar — network image or gradient fallback
                    widget.recipientAvatar != null &&
                            widget.recipientAvatar!.isNotEmpty
                        ? ClipOval(
                          child: Image.network(
                            widget.recipientAvatar!,
                            width: 32,
                            height: 32,
                            fit: BoxFit.cover,
                            errorBuilder:
                                (_, __, ___) => Container(
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: LinearGradient(colors: _grad),
                                  ),
                                  child: Center(
                                    child: Text(
                                      widget.recipientName.isNotEmpty
                                          ? widget.recipientName[0]
                                              .toUpperCase()
                                          : '?',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white,
                                        height: 1,
                                      ),
                                    ),
                                  ),
                                ),
                          ),
                        )
                        : Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(colors: _grad),
                          ),
                          child: Center(
                            child: Text(
                              widget.recipientName.isNotEmpty
                                  ? widget.recipientName[0].toUpperCase()
                                  : '?',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                height: 1,
                              ),
                            ),
                          ),
                        ),
                    SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          SG.recipientCompleted(widget.recipientName),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (widget.completedAt != null)
                          Text(
                            _formatCompletionTime(widget.completedAt!),
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.45),
                              fontSize: 11,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // ── Photo in 1:1 Locket frame ──
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: AspectRatio(
                  aspectRatio: 1,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(32),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        // Conditional: video or photo
                        if (_isVideo)
                          _buildVideoPlayer()
                        else
                          Image.network(
                            widget.proofPhotoUrl,
                            fit: BoxFit.cover,
                            errorBuilder:
                                (_, __, ___) => Container(
                                  color: const Color(0xFF1A1A2E),
                                  child: Center(
                                    child: Icon(
                                      Icons.camera_alt_rounded,
                                      size: 48,
                                      color: Colors.white.withValues(
                                        alpha: 0.12,
                                      ),
                                    ),
                                  ),
                                ),
                          ),
                        // Bottom gradient for task label
                        Positioned(
                          bottom: 0,
                          left: 0,
                          right: 0,
                          child: Container(
                            height: 100,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                                colors: [
                                  Colors.black.withValues(alpha: 0.6),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          ),
                        ),
                        // Task label inside frame
                        Positioned(
                          bottom: 16,
                          left: 16,
                          right: 16,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 9,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.12),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.assignment_turned_in_rounded,
                                      size: 14,
                                      color: Colors.white.withValues(
                                        alpha: 0.6,
                                      ),
                                    ),
                                    const SizedBox(width: 7),
                                    Flexible(
                                      child: Text(
                                        widget.taskContent,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // ── Reaction bar ──
              _reactionBar(),

              const SizedBox(height: 12),

              // ── ⭐ Star Rating (Premium) ──
              _buildStarRating(),

              SizedBox(height: pad.bottom + 16),
            ],
          ),
          // ═══ Flash overlay ═══
          AnimatedBuilder(
            animation: _flashCtl,
            builder: (_, __) {
              final v = _flashCtl.value;
              final op =
                  v < 0.2 ? v / 0.2 * 0.25 : 0.25 * (1.0 - (v - 0.2) / 0.8);
              final c =
                  _selectedIdx != null
                      ? _reactionColor(_selectedIdx!)
                      : AppColors.primary;
              return IgnorePointer(
                child: Container(
                  color: c.withValues(alpha: op.clamp(0.0, 1.0)),
                ),
              );
            },
          ),
          // ═══ Particles ═══
          ..._particles.map(_buildParticle),
        ],
      ),
    );
  }

  String _formatCompletionTime(DateTime completedAt) {
    final now = DateTime.now();
    final diff = now.difference(completedAt);
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    final h =
        completedAt.hour == 0
            ? 12
            : (completedAt.hour > 12
                ? completedAt.hour - 12
                : completedAt.hour);
    final amPm = completedAt.hour >= 12 ? 'PM' : 'AM';
    final m = completedAt.minute.toString().padLeft(2, '0');
    if (diff.inDays < 7) return '${diff.inDays}d ago · $h:$m $amPm';
    return '${completedAt.day}/${completedAt.month} · $h:$m $amPm';
  }

  // ═══ Glass button ═══
  Widget _glassButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
            ),
            child: Icon(icon, size: 18, color: Colors.white),
          ),
        ),
      ),
    );
  }

  // ═══ Reaction bar ═══
  Widget _reactionBar() {
    return Center(
      child: AnimatedBuilder(
        animation: _bounceCtl,
        builder: (_, child) {
          final t = _bounceCtl.value;
          final s = t < 0.3 ? 1.0 + sin(t / 0.3 * pi) * 0.06 : 1.0;
          return Transform.scale(scale: s, child: child);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(_reactions.length, (i) {
              final r = _reactions[i];
              final sel = i == _selectedIdx;
              return GestureDetector(
                onTap: () => _onReaction(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOut,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: sel ? 48 : 40,
                  height: sel ? 48 : 40,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors:
                          sel
                              ? r.gradient
                              : [
                                r.gradient[0].withValues(alpha: 0.12),
                                r.gradient[1].withValues(alpha: 0.06),
                              ],
                    ),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color:
                          sel
                              ? Colors.white.withValues(alpha: 0.25)
                              : r.gradient[0].withValues(alpha: 0.12),
                      width: sel ? 1.5 : 0.5,
                    ),
                    boxShadow:
                        sel
                            ? [
                              BoxShadow(
                                color: r.gradient[0].withValues(alpha: 0.3),
                                blurRadius: 12,
                              ),
                            ]
                            : null,
                  ),
                  child: Center(
                    child: AnimatedScale(
                      scale: sel ? 1.15 : 1.0,
                      duration: const Duration(milliseconds: 200),
                      child: Icon(
                        r.icon,
                        size: sel ? 21 : 17,
                        color:
                            sel
                                ? Colors.white
                                : r.gradient[0].withValues(alpha: 0.55),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  // ═══ Particles ═══
  Widget _buildParticle(_Particle p) {
    return AnimatedBuilder(
      animation: p.ctl,
      builder: (ctx, _) {
        final t = p.ctl.value;
        final w = MediaQuery.of(ctx).size.width;
        final h = MediaQuery.of(ctx).size.height;
        final dur = p.ctl.duration!.inMilliseconds / 1000.0;
        final el = t * dur;
        double x, y, op, sc, r;

        switch (p.type) {
          case _PType.burst:
            x = w * p.sx + p.vx * el;
            y = h * p.sy + p.vy * el + 0.5 * p.g * el * el;
            sc =
                t < 0.1
                    ? (t / 0.1) * 1.3
                    : t < 0.2
                    ? 1.3 - (t - 0.1) / 0.1 * 0.3
                    : 1.0;
            op = t > 0.5 ? (1.0 - (t - 0.5) / 0.5) : 1.0;
            r = p.rot * el;
          case _PType.rise:
            final e = Curves.easeOutCubic.transform(t);
            x = w * p.sx + sin(e * pi * 2.5) * 30 + p.vx * e * 0.5;
            y = h * p.sy + p.vy * e;
            sc =
                t < 0.15
                    ? (t / 0.15) * 1.2
                    : t < 0.3
                    ? 1.2 - (t - 0.15) / 0.15 * 0.2
                    : 1.0;
            op = t > 0.6 ? (1.0 - (t - 0.6) / 0.4) : 1.0;
            r = sin(t * pi * 4) * 0.3;
          case _PType.sparkle:
            x = w * p.sx + p.vx * el;
            y = h * p.sy + p.vy * el + 0.5 * p.g * el * el;
            sc = t < 0.2 ? t / 0.2 * 1.5 : 1.5 * (1.0 - (t - 0.2) / 0.8);
            op = 1.0 - t;
            r = 0;
        }

        Widget child;
        if (p.icon != null) {
          child = Container(
            width: p.sz,
            height: p.sz,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [p.color, p.color.withValues(alpha: 0.7)],
              ),
              boxShadow: [
                BoxShadow(color: p.color.withValues(alpha: 0.4), blurRadius: 6),
              ],
            ),
            child: Icon(p.icon, size: p.sz * 0.55, color: Colors.white),
          );
        } else {
          child = Container(
            width: p.sz,
            height: p.sz,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: p.color,
              boxShadow: [
                BoxShadow(color: p.color.withValues(alpha: 0.6), blurRadius: 4),
              ],
            ),
          );
        }

        return Positioned(
          left: x.clamp(-100.0, w + 100),
          top: y.clamp(-100.0, h + 100),
          child: Opacity(
            opacity: op.clamp(0.0, 1.0),
            child: Transform.scale(
              scale: sc.clamp(0.0, 3.0),
              child: Transform.rotate(angle: r, child: child),
            ),
          ),
        );
      },
    );
  }

  // ═══ Star Rating (Premium) ═══
  Widget _buildStarRating() {
    final isPremium = ref.watch(isPremiumProvider);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          // Star row
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (i) {
              final filled = i < _starRating;
              return GestureDetector(
                onTap: () async {
                  if (!isPremium) {
                    await showPremiumGate(context, ref, feature: SG.starRating);
                    return;
                  }
                  HapticFeedback.lightImpact();
                  setState(() {
                    _starRating = i + 1;
                    _showReviewField = true;
                  });
                  // Auto-save rating
                  if (widget.taskId != null) {
                    final user = ref.read(currentUserProvider);
                    final userId = ref.read(currentUserIdProvider);
                    ref
                        .read(taskRepositoryProvider)
                        .addRating(
                          widget.taskId!,
                          i + 1,
                          reviewerName: user?.displayName ?? SG.friends,
                          reviewerId: userId ?? '',
                        );
                  }
                },
                child: AnimatedContainer(
                  duration: Duration(milliseconds: 200),
                  padding: EdgeInsets.all(4),
                  child: Icon(
                    filled ? Icons.star_rounded : Icons.star_border_rounded,
                    size: 28,
                    color:
                        filled
                            ? const Color(0xFFFFD700)
                            : isPremium
                            ? Colors.white38
                            : Colors.white12,
                  ),
                ),
              );
            }),
            // Lock icon for non-premium
          ),
          if (!isPremium)
            Padding(
              padding: EdgeInsets.only(top: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.lock,
                    size: 11,
                    color: Color(0xFFFFD700).withValues(alpha: 0.6),
                  ),
                  SizedBox(width: 4),
                  Text(
                    SG.premium,
                    style: TextStyle(
                      color: Color(0xFFFFD700).withValues(alpha: 0.6),
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          // Review text field
          if (_showReviewField && isPremium)
            Padding(
              padding: EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _reviewController,
                      style: TextStyle(color: Colors.white, fontSize: 13),
                      decoration: InputDecoration(
                        hintText: SG.shortComment,
                        hintStyle: TextStyle(
                          color: Colors.white38,
                          fontSize: 13,
                        ),
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        filled: true,
                        fillColor: Colors.white.withValues(alpha: 0.06),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      maxLength: 100,
                    ),
                  ),
                  SizedBox(width: 8),
                  GestureDetector(
                    onTap: () {
                      if (widget.taskId != null &&
                          _reviewController.text.trim().isNotEmpty) {
                        final user = ref.read(currentUserProvider);
                        final userId = ref.read(currentUserIdProvider);
                        ref
                            .read(taskRepositoryProvider)
                            .addRating(
                              widget.taskId!,
                              _starRating,
                              reviewText: _reviewController.text.trim(),
                              reviewerName: user?.displayName ?? SG.friends,
                              reviewerId: userId ?? '',
                            );
                        AppSnackbar.showSuccess(context, s.ratingSubmitted);
                        setState(() => _showReviewField = false);
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFD700).withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.send_rounded,
                        size: 16,
                        color: Color(0xFFFFD700),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

// ═══ Data ═══
class _Reaction {
  final String label;
  final IconData icon;
  final List<Color> gradient;
  const _Reaction(this.label, this.icon, this.gradient);
}

enum _PType { burst, rise, sparkle }

class _Particle {
  final Color color;
  final IconData? icon;
  final AnimationController ctl;
  final _PType type;
  final double sx, sy, vx, vy, g, sz, rot;
  final Duration delay;
  _Particle({
    required this.color,
    this.icon,
    required this.ctl,
    required this.type,
    required this.sx,
    required this.sy,
    required this.vx,
    required this.vy,
    required this.g,
    required this.sz,
    required this.rot,
    required this.delay,
  });
}
