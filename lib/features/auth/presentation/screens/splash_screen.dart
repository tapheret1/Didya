import 'dart:async';
import 'dart:math';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';

/// Splash Screen — Premium loading vibe with Didya logo
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _mainController;
  late AnimationController _pulseController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _progressAnimation;
  late Animation<double> _taglineFade;
  Timer? _navigateTimer;

  @override
  void initState() {
    super.initState();

    _mainController = AnimationController(
      duration: const Duration(milliseconds: 4500),
      vsync: this,
    );

    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.0, 0.35, curve: Curves.easeOut),
      ),
    );

    _scaleAnimation = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.0, 0.4, curve: Curves.elasticOut),
      ),
    );

    _taglineFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.3, 0.6, curve: Curves.easeOut),
      ),
    );

    _progressAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.2, 0.9, curve: Curves.easeInOut),
      ),
    );

    _mainController.forward();

    _navigateTimer = Timer(const Duration(milliseconds: 5000), () async {
      if (!mounted) return;
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        // Check if registration is complete (has email/password provider)
        final hasEmailProvider = user.providerData.any(
          (info) => info.providerId == 'password',
        );
        if (hasEmailProvider) {
          context.go('/home');
        } else {
          // Phone-only auth = incomplete registration → sign out
          await FirebaseAuth.instance.signOut();
          if (mounted) context.go('/login');
        }
      } else {
        context.go('/login');
      }
    });
  }

  @override
  void dispose() {
    _navigateTimer?.cancel();
    _mainController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: Stack(
          children: [
            // Floating particles
            ..._buildParticles(context),
            // Main content
            AnimatedBuilder(
              animation: _mainController,
              builder: (context, child) {
                return Opacity(
                  opacity: _fadeAnimation.value,
                  child: Transform.scale(
                    scale: _scaleAnimation.value,
                    child: child,
                  ),
                );
              },
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Spacer(flex: 3),
                    _buildDidyaLogo(),
                    const SizedBox(height: 28),
                    _buildTagline(),
                    const Spacer(flex: 4),
                    _buildLoadingSection(),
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

  // ─── DIDYA LOGO ───
  Widget _buildDidyaLogo() {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        final pulseValue = 1.0 + (_pulseController.value * 0.03);
        return Transform.scale(scale: pulseValue, child: child);
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Logo image — clean, no frame
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(32),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.35),
                  blurRadius: 40,
                  spreadRadius: 8,
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(32),
              child: Image.asset(
                'assets/icons/app_icon.png',
                width: 120,
                height: 120,
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(height: 20),
          // "Didya" wordmark
          Text(
            'Didya',
            style: AppTypography.displayLarge.copyWith(
              fontSize: 36,
              letterSpacing: 2,
              shadows: [
                Shadow(
                  color: AppColors.primary.withValues(alpha: 0.5),
                  blurRadius: 12,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── TAGLINE ───
  Widget _buildTagline() {
    return AnimatedBuilder(
      animation: _taglineFade,
      builder: (context, child) {
        return Opacity(opacity: _taglineFade.value, child: child);
      },
      child: Column(
        children: [
          Text(
            "Don't just remind yourself,",
            style: AppTypography.tagline.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.w300,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'remind the ones you love.',
            style: AppTypography.tagline.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.w300,
              letterSpacing: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  // ─── LOADING BAR ───
  Widget _buildLoadingSection() {
    return AnimatedBuilder(
      animation: _taglineFade,
      builder: (context, child) {
        return Opacity(opacity: _taglineFade.value, child: child);
      },
      child: Column(
        children: [
          AnimatedBuilder(
            animation: _progressAnimation,
            builder: (context, child) {
              return Container(
                width: 200,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(2),
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    width: 200 * _progressAnimation.value,
                    height: 4,
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(2),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.5),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 14),
          Text(
            'LOADING VIBE...',
            style: TextStyle(
              color: AppColors.textSecondary.withValues(alpha: 0.6),
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 3,
            ),
          ),
        ],
      ),
    );
  }

  // ─── FLOATING PARTICLES ───
  List<Widget> _buildParticles(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final random = Random(42); // Fixed seed for consistent layout

    return List.generate(8, (i) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final particleSize = 4.0 + random.nextDouble() * 8;
      final delay = random.nextDouble() * 0.5;

      return Positioned(
        left: x,
        top: y,
        child: AnimatedBuilder(
          animation: _pulseController,
          builder: (context, child) {
            final offset = sin((_pulseController.value + delay) * pi * 2) * 3;
            return Transform.translate(
              offset: Offset(0, offset),
              child: Opacity(
                opacity: 0.15 + (_pulseController.value * 0.15),
                child: child,
              ),
            );
          },
          child: Container(
            width: particleSize,
            height: particleSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  i.isEven
                      ? AppColors.primary.withValues(alpha: 0.6)
                      : const Color(0xFFFFD700).withValues(alpha: 0.6),
                  i.isEven
                      ? AppColors.gradientCoral.withValues(alpha: 0.3)
                      : const Color(0xFF4ECDC4).withValues(alpha: 0.3),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }
}
