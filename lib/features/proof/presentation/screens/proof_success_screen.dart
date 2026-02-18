import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/l10n/app_strings.dart';

/// Proof Success Screen — Immersive celebration with animated confetti & glow
class ProofSuccessScreen extends StatefulWidget {
  const ProofSuccessScreen({super.key});

  @override
  State<ProofSuccessScreen> createState() => _ProofSuccessScreenState();
}

class _ProofSuccessScreenState extends State<ProofSuccessScreen>
    with TickerProviderStateMixin {
  late final AnimationController _bgCtl;
  late final AnimationController _cardCtl;
  late final AnimationController _checkCtl;
  late final AnimationController _confettiCtl;
  final _rng = Random();
  late final List<_ConfettiParticle> _particles;

  @override
  void initState() {
    super.initState();
    HapticFeedback.heavyImpact();

    // Background gradient shimmer
    _bgCtl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);

    // Card slide up
    _cardCtl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    // Check icon pop
    _checkCtl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    // Confetti burst
    _confettiCtl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    );

    // Generate particles
    _particles = List.generate(50, (_) => _ConfettiParticle(_rng));

    // Stagger animations
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) _confettiCtl.forward();
    });
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) _cardCtl.forward();
    });
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        _checkCtl.forward();
        HapticFeedback.mediumImpact();
      }
    });
  }

  @override
  void dispose() {
    _bgCtl.dispose();
    _cardCtl.dispose();
    _checkCtl.dispose();
    _confettiCtl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);

    return Scaffold(
      body: Stack(
        children: [
          // ═══ Animated gradient background ═══
          AnimatedBuilder(
            animation: _bgCtl,
            builder: (_, __) {
              final t = _bgCtl.value;
              return Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment(-1.0 + t * 0.5, -1.0),
                    end: Alignment(1.0 - t * 0.5, 1.0),
                    colors: const [
                      Color(0xFF1A1B2E),
                      Color(0xFF251A30),
                      Color(0xFF2E1A2A),
                      Color(0xFF1A1B2E),
                    ],
                    stops: [0.0, 0.3 + t * 0.1, 0.7 - t * 0.1, 1.0],
                  ),
                ),
              );
            },
          ),

          // ═══ Glow orbs ═══
          ..._buildGlowOrbs(),

          // ═══ Confetti particles ═══
          AnimatedBuilder(
            animation: _confettiCtl,
            builder: (_, __) {
              return CustomPaint(
                size: mq.size,
                painter: _ConfettiPainter(
                  particles: _particles,
                  progress: _confettiCtl.value,
                ),
              );
            },
          ),

          // ═══ Bottom card ═══
          Align(
            alignment: Alignment.bottomCenter,
            child: AnimatedBuilder(
              animation: _cardCtl,
              builder: (_, child) {
                final t = Curves.easeOutBack.transform(_cardCtl.value);
                return Transform.translate(
                  offset: Offset(0, 120 * (1 - t)),
                  child: Opacity(opacity: t.clamp(0.0, 1.0), child: child),
                );
              },
              child: Container(
                margin: const EdgeInsets.all(0),
                padding: const EdgeInsets.fromLTRB(28, 72, 28, 40),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF252640), Color(0xFF1A1B2E)],
                  ),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(36),
                  ),
                  border: Border(
                    top: BorderSide(
                      color: const Color(0xFFFF6B8A).withValues(alpha: 0.3),
                      width: 1,
                    ),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFF6B8A).withValues(alpha: 0.15),
                      blurRadius: 60,
                      offset: const Offset(0, -20),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // ── Checkmark ──
                    Transform.translate(
                      offset: const Offset(0, -100),
                      child: AnimatedBuilder(
                        animation: _checkCtl,
                        builder: (_, __) {
                          final t = _checkCtl.value;
                          final scale =
                              t < 0.5
                                  ? Curves.easeOutBack.transform(
                                    (t / 0.5).clamp(0.0, 1.0),
                                  )
                                  : 1.0 + sin((t - 0.5) / 0.5 * pi * 2) * 0.05;
                          final glow = t < 0.5 ? t * 2 : 1.0;
                          return Transform.scale(
                            scale: scale.clamp(0.0, 2.0),
                            child: Container(
                              width: 110,
                              height: 110,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: const LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Color(0xFFFF6B8A),
                                    Color(0xFFE5456B),
                                  ],
                                ),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.8),
                                  width: 4,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(
                                      0xFFFF6B8A,
                                    ).withValues(alpha: 0.5 * glow),
                                    blurRadius: 30,
                                    spreadRadius: 5,
                                  ),
                                  BoxShadow(
                                    color: const Color(
                                      0xFFFFA07A,
                                    ).withValues(alpha: 0.2 * glow),
                                    blurRadius: 50,
                                    spreadRadius: 10,
                                  ),
                                ],
                              ),
                              child: Icon(
                                Icons.check_rounded,
                                color: Colors.white.withValues(alpha: 
                                  t.clamp(0.0, 1.0),
                                ),
                                size: 56,
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    Transform.translate(
                      offset: const Offset(0, -60),
                      child: Column(
                        children: [
                          // Title with shimmer
                          ShaderMask(
                            shaderCallback: (bounds) {
                              return const LinearGradient(
                                colors: [
                                  Color(0xFFFF6B8A),
                                  Color(0xFFFFFFFF),
                                  Color(0xFFFF6B8A),
                                ],
                              ).createShader(bounds);
                            },
                            child: const Text(
                              'Done! 🎉',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 38,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1,
                              ),
                            ),
                          ),
                          SizedBox(height: 14),
                          Text(
                            SG.proofSuccessMsg,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.6),
                              fontSize: 15,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 36),

                          // ── Back to Home button ──
                          SizedBox(
                            width: double.infinity,
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(28),
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFFFF6B8A),
                                    Color(0xFFFF8A7A),
                                  ],
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(
                                      0xFFFF6B8A,
                                    ).withValues(alpha: 0.4),
                                    blurRadius: 20,
                                    offset: Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: ElevatedButton(
                                onPressed: () => context.go('/home'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  shadowColor: Colors.transparent,
                                  padding: EdgeInsets.symmetric(
                                    vertical: 16,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(28),
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.home_rounded, size: 20),
                                    SizedBox(width: 8),
                                    Text(
                                      SG.goHome,
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: mq.padding.bottom),
                        ],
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

  // ═══ Glow orbs for depth ═══
  List<Widget> _buildGlowOrbs() {
    return [
      Positioned(
        top: -60,
        left: -40,
        child: AnimatedBuilder(
          animation: _bgCtl,
          builder: (_, __) {
            final t = _bgCtl.value;
            return Container(
              width: 200 + t * 40,
              height: 200 + t * 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFFFF6B8A).withValues(alpha: 0.3 * (0.5 + t * 0.5)),
                    Colors.transparent,
                  ],
                ),
              ),
            );
          },
        ),
      ),
      Positioned(
        top: 120,
        right: -60,
        child: AnimatedBuilder(
          animation: _bgCtl,
          builder: (_, __) {
            final t = 1.0 - _bgCtl.value;
            return Container(
              width: 180 + t * 30,
              height: 180 + t * 30,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFFFF8A7A).withValues(alpha: 0.2 * (0.5 + t * 0.5)),
                    Colors.transparent,
                  ],
                ),
              ),
            );
          },
        ),
      ),
      Positioned(
        bottom: 200,
        left: 60,
        child: AnimatedBuilder(
          animation: _bgCtl,
          builder: (_, __) {
            final t = _bgCtl.value;
            return Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFFFFA07A).withValues(alpha: 0.15 * (0.5 + t * 0.5)),
                    Colors.transparent,
                  ],
                ),
              ),
            );
          },
        ),
      ),
    ];
  }
}

// ═══ Confetti Data ═══
class _ConfettiParticle {
  final double startX; // 0..1
  final double startY; // 0..1
  final double angle;
  final double speed;
  final double size;
  final double rotSpeed;
  final Color color;
  final int shape; // 0=circle, 1=square, 2=star

  _ConfettiParticle(Random rng)
    : startX = rng.nextDouble(),
      startY = rng.nextDouble() * 0.3,
      angle = rng.nextDouble() * 2 * pi,
      speed = 0.3 + rng.nextDouble() * 0.7,
      size = 4 + rng.nextDouble() * 8,
      rotSpeed = (rng.nextDouble() - 0.5) * 10,
      color =
          [
            const Color(0xFFFF6B9D),
            const Color(0xFFFF9DB5),
            const Color(0xFFFF8A7A),
            const Color(0xFFFFA07A),
            const Color(0xFFFFB5C5),
            const Color(0xFFFFFFFF),
            const Color(0xFFE5456B),
            const Color(0xFFFF6B8A),
            const Color(0xFFFFC0CB),
          ][rng.nextInt(9)],
      shape = rng.nextInt(3);
}

class _ConfettiPainter extends CustomPainter {
  final List<_ConfettiParticle> particles;
  final double progress;

  _ConfettiPainter({required this.particles, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in particles) {
      final t = progress;
      // Ease out for initial burst, then gravity
      final easedT = t < 0.3 ? Curves.easeOut.transform(t / 0.3) * 0.3 : t;

      final dx = cos(p.angle) * p.speed * easedT * size.width * 0.8;
      final dy =
          sin(p.angle) * p.speed * easedT * size.height * 0.3 +
          0.5 * 400 * easedT * easedT; // gravity
      final x = p.startX * size.width + dx;
      final y = p.startY * size.height + dy;

      // Fade out near end
      final opacity = t > 0.6 ? (1.0 - (t - 0.6) / 0.4) : 1.0;
      // Scale pop at start
      final scale =
          t < 0.1
              ? t / 0.1 * 1.5
              : t < 0.2
              ? 1.5 - (t - 0.1) / 0.1 * 0.5
              : 1.0;

      final paint =
          Paint()
            ..color = p.color.withValues(alpha: (opacity * 0.9).clamp(0.0, 1.0))
            ..style = PaintingStyle.fill;

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(p.rotSpeed * easedT);
      canvas.scale(scale);

      final s = p.size;
      switch (p.shape) {
        case 0: // circle
          canvas.drawCircle(Offset.zero, s / 2, paint);
          break;
        case 1: // square
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(center: Offset.zero, width: s, height: s),
              const Radius.circular(1.5),
            ),
            paint,
          );
          break;
        case 2: // star / diamond
          final path = Path();
          path.moveTo(0, -s / 2);
          path.lineTo(s / 4, 0);
          path.lineTo(0, s / 2);
          path.lineTo(-s / 4, 0);
          path.close();
          canvas.drawPath(path, paint);
          break;
      }

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
