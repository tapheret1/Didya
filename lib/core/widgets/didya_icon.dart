import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Custom icon badges for Didya — gradient-filled mini stickers
/// Usage: DidyaIcon.inbox(), DidyaIcon.done(), DidyaIcon.waiting(), etc.
class DidyaIcon extends StatelessWidget {
  final Widget child;
  final double size;
  final Color color;
  final Color accentColor;
  final double borderRadius;
  final bool showGlow;

  const DidyaIcon({
    super.key,
    required this.child,
    this.size = 28,
    this.color = AppColors.primary,
    this.accentColor = const Color(0xFFFF6B9D),
    this.borderRadius = 10,
    this.showGlow = true,
  });

  // ─── Pre-built icon factories ───

  /// Inbox / Cần làm — pink envelope look
  factory DidyaIcon.inbox({double size = 28}) => DidyaIcon(
    size: size,
    color: AppColors.primary,
    accentColor: const Color(0xFFFF6B9D),
    child: _buildShape(size, [
      // Envelope body
      Positioned(
        bottom: size * 0.2,
        left: size * 0.15,
        child: Container(
          width: size * 0.7,
          height: size * 0.4,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.95),
            borderRadius: BorderRadius.circular(size * 0.08),
          ),
        ),
      ),
      // Envelope flap (triangle)
      Positioned(
        top: size * 0.2,
        left: size * 0.15,
        child: CustomPaint(
          size: Size(size * 0.7, size * 0.3),
          painter: _TrianglePainter(Colors.white.withValues(alpha: 0.7)),
        ),
      ),
      // Small dot accent
      Positioned(
        top: size * 0.15,
        right: size * 0.15,
        child: Container(
          width: size * 0.15,
          height: size * 0.15,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
        ),
      ),
    ]),
  );

  /// Done / Xong — green checkmark
  factory DidyaIcon.done({double size = 28}) => DidyaIcon(
    size: size,
    color: const Color(0xFF2ECC71),
    accentColor: const Color(0xFF4ECDC4),
    child: _buildShape(size, [
      Center(
        child: CustomPaint(
          size: Size(size * 0.5, size * 0.4),
          painter: _CheckPainter(Colors.white),
        ),
      ),
    ]),
  );

  /// Waiting / Chờ bạn — orange hourglass
  factory DidyaIcon.waiting({double size = 28}) => DidyaIcon(
    size: size,
    color: const Color(0xFFFF9F43),
    accentColor: const Color(0xFFFFB347),
    child: _buildShape(size, [
      Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Top half
            Container(
              width: size * 0.35,
              height: size * 0.18,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.9),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(size * 0.12),
                  topRight: Radius.circular(size * 0.12),
                ),
              ),
            ),
            // Narrow middle
            Container(
              width: size * 0.1,
              height: size * 0.06,
              color: Colors.white.withValues(alpha: 0.7),
            ),
            // Bottom half
            Container(
              width: size * 0.35,
              height: size * 0.18,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.9),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(size * 0.12),
                  bottomRight: Radius.circular(size * 0.12),
                ),
              ),
            ),
          ],
        ),
      ),
    ]),
  );

  /// Buzz / Notification bell — coral bell
  factory DidyaIcon.buzz({double size = 28}) => DidyaIcon(
    size: size,
    color: AppColors.primary,
    accentColor: AppColors.gradientCoral,
    child: _buildShape(size, [
      Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Bell top dome
            Container(
              width: size * 0.4,
              height: size * 0.35,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.9),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(size * 0.2),
                  topRight: Radius.circular(size * 0.2),
                ),
              ),
            ),
            // Bell bottom
            Container(
              width: size * 0.5,
              height: size * 0.08,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.95),
                borderRadius: BorderRadius.circular(size * 0.04),
              ),
            ),
            SizedBox(height: size * 0.03),
            // Clapper
            Container(
              width: size * 0.1,
              height: size * 0.1,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
      ),
    ]),
  );

  /// Star / Achievement — yellow star
  factory DidyaIcon.star({double size = 28}) => DidyaIcon(
    size: size,
    color: const Color(0xFFFFD700),
    accentColor: const Color(0xFFFFA502),
    child: _buildShape(size, [
      Center(
        child: CustomPaint(
          size: Size(size * 0.55, size * 0.55),
          painter: _StarPainter(Colors.white),
        ),
      ),
    ]),
  );

  /// Camera / Proof — teal camera
  factory DidyaIcon.camera({double size = 28}) => DidyaIcon(
    size: size,
    color: const Color(0xFF00B894),
    accentColor: const Color(0xFF4ECDC4),
    child: _buildShape(size, [
      Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Top flash
            Container(
              width: size * 0.15,
              height: size * 0.06,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            SizedBox(height: size * 0.03),
            // Camera body
            Container(
              width: size * 0.5,
              height: size * 0.32,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(size * 0.06),
              ),
              child: Center(
                child: Container(
                  width: size * 0.18,
                  height: size * 0.18,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFF00B894),
                      width: 2,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ]),
  );

  /// Send / Arrow — gradient send button
  factory DidyaIcon.send({double size = 28}) => DidyaIcon(
    size: size,
    color: AppColors.primary,
    accentColor: AppColors.gradientCoral,
    child: _buildShape(size, [
      Center(
        child: Transform.rotate(
          angle: -0.4,
          child: CustomPaint(
            size: Size(size * 0.45, size * 0.45),
            painter: _ArrowPainter(Colors.white),
          ),
        ),
      ),
    ]),
  );

  static Widget _buildShape(double size, List<Widget> children) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(alignment: Alignment.center, children: children),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color, accentColor],
        ),
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow:
            showGlow
                ? [
                  BoxShadow(
                    color: color.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
                : null,
      ),
      child: child,
    );
  }
}

// ─── Custom painters ───

class _TrianglePainter extends CustomPainter {
  final Color color;
  _TrianglePainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path =
        Path()
          ..moveTo(size.width / 2, size.height)
          ..lineTo(0, 0)
          ..lineTo(size.width, 0)
          ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CheckPainter extends CustomPainter {
  final Color color;
  _CheckPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = color
          ..strokeWidth = size.width * 0.18
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke;
    final path =
        Path()
          ..moveTo(size.width * 0.15, size.height * 0.55)
          ..lineTo(size.width * 0.4, size.height * 0.85)
          ..lineTo(size.width * 0.85, size.height * 0.15);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _StarPainter extends CustomPainter {
  final Color color;
  _StarPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = Path();
    const points = 5;
    final outerRadius = size.width / 2;
    final innerRadius = outerRadius * 0.4;
    final center = Offset(size.width / 2, size.height / 2);

    for (int i = 0; i < points * 2; i++) {
      final radius = i.isEven ? outerRadius : innerRadius;
      final angle = (i * 3.14159 / points) - (3.14159 / 2);
      final x = center.dx + radius * _cos(angle);
      final y = center.dy + radius * _sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  double _cos(double angle) => angle == 0 ? 1 : _mathCos(angle);
  double _sin(double angle) => _mathSin(angle);

  static double _mathCos(double x) {
    // Simple cos approximation
    x = x % (2 * 3.14159);
    double result = 1;
    double term = 1;
    for (int i = 1; i <= 10; i++) {
      term *= -x * x / ((2 * i - 1) * (2 * i));
      result += term;
    }
    return result;
  }

  static double _mathSin(double x) {
    x = x % (2 * 3.14159);
    double result = x;
    double term = x;
    for (int i = 1; i <= 10; i++) {
      term *= -x * x / ((2 * i) * (2 * i + 1));
      result += term;
    }
    return result;
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ArrowPainter extends CustomPainter {
  final Color color;
  _ArrowPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path =
        Path()
          ..moveTo(0, size.height)
          ..lineTo(size.width, size.height / 2)
          ..lineTo(0, 0)
          ..lineTo(size.width * 0.25, size.height / 2)
          ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
