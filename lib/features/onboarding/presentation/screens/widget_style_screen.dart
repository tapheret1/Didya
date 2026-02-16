import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/l10n/app_strings.dart';

/// Widget Style Picker Screen — Chọn Phong Cách Widget
/// Each theme has unique decorations, patterns, and personality
class WidgetStyleScreen extends StatefulWidget {
  const WidgetStyleScreen({super.key});

  @override
  State<WidgetStyleScreen> createState() => _WidgetStyleScreenState();
}

/// Defines a complete visual theme for a widget
class _WidgetSkin {
  final String name;
  final String desc;
  final IconData icon;
  final Color primary;
  final Color bg;
  final Color text;
  final Color accent;
  final String previewEmoji;
  final List<String> scatterEmojis; // floating emoji decorations
  final BorderRadius borderRadius;
  final double borderWidth;
  final bool hasDashedBorder;
  final bool hasGlow;
  final bool isSeasonal;
  final List<Color>? gradientBg; // gradient background overlay

  const _WidgetSkin({
    required this.name,
    required this.desc,
    required this.icon,
    required this.primary,
    required this.bg,
    required this.text,
    required this.accent,
    required this.previewEmoji,
    this.scatterEmojis = const [],
    this.borderRadius = const BorderRadius.all(Radius.circular(20)),
    this.borderWidth = 2,
    this.hasDashedBorder = false,
    this.hasGlow = false,
    this.isSeasonal = false,
    this.gradientBg,
  });
}

class _WidgetStyleScreenState extends State<WidgetStyleScreen>
    with SingleTickerProviderStateMixin {
  int _selectedThemeIndex = 0;
  late AnimationController _floatController;

  static List<_WidgetSkin> get _themes => [
    // ─── BASE THEMES ────────────────────────
    _WidgetSkin(
      name: SG.themeDidyaRose,
      desc: SG.themeDidyaRoseDesc,
      icon: Icons.auto_awesome,
      primary: Color(0xFFFF6B8A),
      bg: Color(0xFF1A1B2E),
      text: Color(0xFFFFFFFF),
      accent: Color(0xFF252640),
      previewEmoji: '🌸',
      scatterEmojis: ['✨', '💖', '🌷', '💫'],
      borderRadius: BorderRadius.all(Radius.circular(20)),
      borderWidth: 2,
      hasGlow: true,
      gradientBg: [Color(0xFF1A1B2E), Color(0xFF252640)],
    ),
    _WidgetSkin(
      name: SG.themeRetro,
      desc: SG.themeRetroDesc,
      icon: Icons.gamepad_rounded,
      primary: Color(0xFF39FF14),
      bg: Color(0xFF0A0A0A),
      text: Color(0xFF39FF14),
      accent: Color(0xFF1A1A2E),
      previewEmoji: '👾',
      scatterEmojis: ['🕹️', '🎮', '💾', '📟'],
      borderRadius: BorderRadius.all(Radius.circular(4)),
      borderWidth: 3,
      hasDashedBorder: true,
    ),
    _WidgetSkin(
      name: SG.themeY2K,
      desc: SG.themeY2kDesc,
      icon: Icons.auto_awesome,
      primary: Color(0xFFD500F9),
      bg: Color(0xFF1A0033),
      text: Color(0xFFEA80FC),
      accent: Color(0xFF7C4DFF),
      previewEmoji: '💜',
      scatterEmojis: ['✨', '💎', '⭐', '🔮'],
      borderRadius: BorderRadius.all(Radius.circular(20)),
      borderWidth: 2,
      hasGlow: true,
      gradientBg: [Color(0xFF1A0033), Color(0xFF0D003F)],
    ),

    // ─── SEASONAL THEMES ────────────────────
    _WidgetSkin(
      name: SG.themeTet,
      desc: SG.themeTetDesc,
      icon: Icons.celebration,
      primary: Color(0xFFD32F2F),
      bg: Color(0xFFFFF8E1),
      text: Color(0xFFB71C1C),
      accent: Color(0xFFFFD600),
      previewEmoji: '🧧',
      scatterEmojis: ['🏮', '🧨', '🌸', '🎋'],
      borderRadius: BorderRadius.all(Radius.circular(20)),
      borderWidth: 3,
      isSeasonal: true,
      gradientBg: [Color(0xFFFFF8E1), Color(0xFFFFECB3)],
    ),
    _WidgetSkin(
      name: SG.themeValentine,
      desc: SG.themeValentineDesc,
      icon: Icons.favorite,
      primary: Color(0xFFEC407A),
      bg: Color(0xFFFCE4EC),
      text: Color(0xFFAD1457),
      accent: Color(0xFFF48FB1),
      previewEmoji: '💕',
      scatterEmojis: ['💌', '🌹', '💋', '🦢'],
      borderRadius: BorderRadius.all(Radius.circular(24)),
      borderWidth: 2,
      hasGlow: true,
      isSeasonal: true,
      gradientBg: [Color(0xFFFCE4EC), Color(0xFFF8BBD0)],
    ),
    _WidgetSkin(
      name: SG.themeSummer,
      desc: SG.themeSummerDesc,
      icon: Icons.wb_sunny,
      primary: Color(0xFFFF8F00),
      bg: Color(0xFFFFF3E0),
      text: Color(0xFFE65100),
      accent: Color(0xFF00897B),
      previewEmoji: '☀️',
      scatterEmojis: ['🌊', '🏖️', '🐚', '🍉'],
      borderRadius: BorderRadius.all(Radius.circular(20)),
      borderWidth: 2,
      isSeasonal: true,
      gradientBg: [Color(0xFFFFF3E0), Color(0xFFE0F7FA)],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTitle(),
                    const SizedBox(height: 24),
                    _buildWidgetPreview(),
                    const SizedBox(height: 32),
                    _buildThemeGrid(),
                  ],
                ),
              ),
            ),
            _buildSaveButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () => context.pop(),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.arrow_back_ios_new, size: 18),
            ),
          ),
          TextButton(
            onPressed: () => context.pop(),
            child: Text(SG.skipBtn, style: TextStyle(color: Colors.white70)),
          ),
        ],
      ),
    );
  }

  Widget _buildTitle() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          SG.changeWidgetClothes,
          style: TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 4),
        Text(
          SG.eachStyleUnique,
          style: TextStyle(color: Colors.white54, fontSize: 14),
        ),
      ],
    );
  }

  /// ═════════════════════════════════════════════════════════════
  /// WIDGET PREVIEW — fully animated with decorations per theme
  /// ═════════════════════════════════════════════════════════════
  Widget _buildWidgetPreview() {
    final theme = _themes[_selectedThemeIndex];

    return AnimatedBuilder(
      animation: _floatController,
      builder: (context, child) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
          width: double.infinity,
          decoration: BoxDecoration(
            color: theme.gradientBg != null ? null : theme.bg,
            gradient:
                theme.gradientBg != null
                    ? LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: theme.gradientBg!,
                    )
                    : null,
            borderRadius: theme.borderRadius,
            border:
                theme.hasDashedBorder
                    ? null
                    : Border.all(
                      color: theme.primary.withValues(alpha: 0.6),
                      width: theme.borderWidth,
                    ),
            boxShadow:
                theme.hasGlow
                    ? [
                      BoxShadow(
                        color: theme.primary.withValues(alpha: 0.3),
                        blurRadius: 20,
                        spreadRadius: 2,
                      ),
                    ]
                    : [
                      BoxShadow(
                        color: theme.primary.withValues(alpha: 0.1),
                        blurRadius: 10,
                        spreadRadius: 1,
                      ),
                    ],
          ),
          child: Stack(
            children: [
              // ── Dashed border overlay for Retro ──
              if (theme.hasDashedBorder)
                Positioned.fill(
                  child: CustomPaint(
                    painter: _DashedBorderPainter(
                      color: theme.primary,
                      borderRadius: theme.borderRadius,
                      strokeWidth: theme.borderWidth,
                    ),
                  ),
                ),

              // ── Scatter emoji decorations ──
              ..._buildScatterEmojis(theme),

              // ── Main content ──
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top row: branding
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: theme.primary.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.notifications,
                            color: theme.primary,
                            size: 16,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'DIDYA',
                          style: TextStyle(
                            color: theme.primary,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                          ),
                        ),
                        Spacer(),
                        // Badge
                        if (theme.isSeasonal)
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: theme.primary.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: theme.primary.withValues(alpha: 0.3),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text('🎋', style: TextStyle(fontSize: 10)),
                                SizedBox(width: 2),
                                Text(
                                  SG.seasonLabel,
                                  style: TextStyle(
                                    color: theme.primary,
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        if (!theme.isSeasonal)
                          Text(
                            SG.nowLabel,
                            style: TextStyle(
                              color: theme.text.withValues(alpha: 0.5),
                              fontSize: 12,
                            ),
                          ),
                      ],
                    ),
                    SizedBox(height: 16),
                    // Task text
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            SG.buyBoba,
                            style: TextStyle(
                              color: theme.text,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Text(
                          theme.previewEmoji,
                          style: const TextStyle(fontSize: 28),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Bottom row: avatars + CTA
                    Row(
                      children: [
                        // Mini avatar stack
                        SizedBox(
                          width: 48,
                          height: 24,
                          child: Stack(
                            children: [
                              CircleAvatar(
                                radius: 12,
                                backgroundColor: theme.accent,
                                child: Text(
                                  'V',
                                  style: TextStyle(
                                    color: theme.text,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              Positioned(
                                left: 16,
                                child: CircleAvatar(
                                  radius: 12,
                                  backgroundColor: theme.primary.withValues(
                                    alpha: 0.5,
                                  ),
                                  child: Text(
                                    'L',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Spacer(),
                        // CTA button with unique shape
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: theme.name == SG.themeMinimal ? 16 : 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: theme.primary,
                            borderRadius:
                                theme.name == SG.themeMinimal
                                    ? BorderRadius.circular(4)
                                    : theme.name == 'Retro'
                                    ? BorderRadius.circular(2)
                                    : BorderRadius.circular(16),
                            boxShadow:
                                theme.hasGlow
                                    ? [
                                      BoxShadow(
                                        color: theme.primary.withValues(
                                          alpha: 0.5,
                                        ),
                                        blurRadius: 8,
                                      ),
                                    ]
                                    : [],
                          ),
                          child: Text(
                            SG.takePhotoNow,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              fontFamily:
                                  theme.name == 'Retro' ? 'monospace' : null,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Builds floating emoji decorations scattered around the preview
  List<Widget> _buildScatterEmojis(_WidgetSkin theme) {
    if (theme.scatterEmojis.isEmpty) return [];

    final positions = [
      Alignment(0.9, -0.85),
      Alignment(-0.85, 0.7),
      Alignment(0.75, 0.85),
      Alignment(-0.7, -0.6),
    ];

    return List.generate(min(theme.scatterEmojis.length, positions.length), (
      i,
    ) {
      final offset = sin(_floatController.value * pi * 2 + i * 1.5) * 4;
      return Positioned.fill(
        child: Align(
          alignment: positions[i],
          child: Transform.translate(
            offset: Offset(0, offset),
            child: Text(
              theme.scatterEmojis[i],
              style: TextStyle(
                fontSize: 20,
                color: Colors.white.withValues(alpha: 0.7),
              ),
            ),
          ),
        ),
      );
    });
  }

  /// ═════════════════════════════════════════════════════════════
  /// THEME GRID — cards with mini preview of each theme
  /// ═════════════════════════════════════════════════════════════
  Widget _buildThemeGrid() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              SG.chooseStyle,
              style: AppTypography.titleMedium.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const Spacer(),
            Text(
              '${_themes.length} styles',
              style: TextStyle(color: Colors.white38, fontSize: 13),
            ),
          ],
        ),
        SizedBox(height: 8),
        // Seasonal separator
        _buildSectionLabel(SG.basicSection),
        SizedBox(height: 8),
        _buildThemeRow(0, 5),
        SizedBox(height: 16),
        _buildSectionLabel(SG.seasonalSection),
        const SizedBox(height: 8),
        _buildThemeRow(5, _themes.length),
        // Description
        const SizedBox(height: 16),
        Center(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: Container(
              key: ValueKey(_selectedThemeIndex),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: _themes[_selectedThemeIndex].primary.withValues(
                  alpha: 0.1,
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _themes[_selectedThemeIndex].primary.withValues(
                    alpha: 0.2,
                  ),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _themes[_selectedThemeIndex].previewEmoji,
                    style: TextStyle(fontSize: 16),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _themes[_selectedThemeIndex].desc,
                    style: TextStyle(
                      color: _themes[_selectedThemeIndex].primary,
                      fontSize: 13,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionLabel(String label) {
    return Text(
      label,
      style: TextStyle(
        color: Colors.white54,
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
      ),
    );
  }

  /// Builds a horizontal row of theme cards between startIdx and endIdx
  Widget _buildThemeRow(int startIdx, int endIdx) {
    return SizedBox(
      height: 100,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: endIdx - startIdx,
        itemBuilder: (context, i) {
          final index = startIdx + i;
          final theme = _themes[index];
          final isSelected = _selectedThemeIndex == index;

          return GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() => _selectedThemeIndex = index);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: 88,
              margin: const EdgeInsets.only(right: 10),
              decoration: BoxDecoration(
                color:
                    isSelected
                        ? theme.primary.withValues(alpha: 0.15)
                        : AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color:
                      isSelected
                          ? theme.primary
                          : Colors.white.withValues(alpha: 0.08),
                  width: isSelected ? 2 : 1,
                ),
                boxShadow:
                    isSelected
                        ? [
                          BoxShadow(
                            color: theme.primary.withValues(alpha: 0.3),
                            blurRadius: 8,
                            spreadRadius: 1,
                          ),
                        ]
                        : [],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Mini preview circle with gradient/color
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: theme.bg,
                      borderRadius: theme.borderRadius.clamp(
                        Radius.zero,
                        const Radius.circular(22),
                      ),
                      border: Border.all(
                        color: theme.primary.withValues(alpha: 0.6),
                        width: theme.borderWidth.clamp(1, 2),
                      ),
                      boxShadow:
                          theme.hasGlow
                              ? [
                                BoxShadow(
                                  color: theme.primary.withValues(alpha: 0.4),
                                  blurRadius: 6,
                                ),
                              ]
                              : [],
                    ),
                    child: Center(
                      child: Text(
                        theme.previewEmoji,
                        style: const TextStyle(fontSize: 20),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    theme.name,
                    style: TextStyle(
                      color: isSelected ? theme.primary : Colors.white70,
                      fontSize: 12,
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSaveButton() {
    final theme = _themes[_selectedThemeIndex];
    return Padding(
      padding: EdgeInsets.all(16),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: () {
            HapticFeedback.mediumImpact();
            context.pop();
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: theme.primary,
            foregroundColor: Colors.white,
            padding: EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                SG.saveStyle,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.check_circle_outline),
            ],
          ),
        ),
      ),
    );
  }
}

/// Custom painter for dashed border effect (used by Retro theme)
class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final BorderRadius borderRadius;
  final double strokeWidth;

  _DashedBorderPainter({
    required this.color,
    required this.borderRadius,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = color
          ..strokeWidth = strokeWidth
          ..style = PaintingStyle.stroke;

    final path =
        Path()..addRRect(
          borderRadius
              .resolve(TextDirection.ltr)
              .toRRect(Rect.fromLTWH(0, 0, size.width, size.height)),
        );

    // Draw dashed path
    final dashWidth = 6.0;
    final dashSpace = 4.0;
    final pathMetrics = path.computeMetrics();
    for (final metric in pathMetrics) {
      double distance = 0;
      while (distance < metric.length) {
        final end = distance + dashWidth;
        canvas.drawPath(
          metric.extractPath(distance, end.clamp(0, metric.length)),
          paint,
        );
        distance = end + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter old) =>
      old.color != color || old.strokeWidth != strokeWidth;
}

/// Extension to clamp BorderRadius
extension _BorderRadiusClamp on BorderRadius {
  BorderRadius clamp(Radius min, Radius max) {
    return BorderRadius.only(
      topLeft: Radius.circular(topLeft.x.clamp(min.x, max.x)),
      topRight: Radius.circular(topRight.x.clamp(min.x, max.x)),
      bottomLeft: Radius.circular(bottomLeft.x.clamp(min.x, max.x)),
      bottomRight: Radius.circular(bottomRight.x.clamp(min.x, max.x)),
    );
  }
}
