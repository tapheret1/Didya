import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';

import '../../data/reminder_draft_provider.dart';
import '../../../../core/l10n/app_strings.dart';

/// ─── Note color palette (softer, modern tones) ───
class NoteColor {
  final String name;
  final Color color;
  final Color textColor;
  final Color accentColor; // subtle accent for glow / borders
  final Color gradientEnd; // second stop of a subtle gradient

  const NoteColor(
    this.name,
    this.color,
    this.textColor,
    this.accentColor,
    this.gradientEnd,
  );

  static const buttercream = NoteColor(
    'buttercream',
    Color(0xFFFFF8DC),
    Color(0xFF5D4E37),
    Color(0xFFFFE4A1),
    Color(0xFFFFF1C1),
  );
  static const blush = NoteColor(
    'blush',
    Color(0xFFFFD6E8),
    Color(0xFF6B3A5C),
    Color(0xFFFFB3D9),
    Color(0xFFFFE6F0),
  );
  static const sky = NoteColor(
    'sky',
    Color(0xFFD4F1F9),
    Color(0xFF2E5A6B),
    Color(0xFFA8E6F0),
    Color(0xFFE6F8FC),
  );
  static const peach = NoteColor(
    'peach',
    Color(0xFFFFE0CC),
    Color(0xFF6B4233),
    Color(0xFFFFCBA4),
    Color(0xFFFFF0E6),
  );
  static const mint = NoteColor(
    'mint',
    Color(0xFFD4F5D4),
    Color(0xFF2D5A2D),
    Color(0xFFA8E6A8),
    Color(0xFFE6FAE6),
  );
  static const lavender = NoteColor(
    'lavender',
    Color(0xFFE0D4F5),
    Color(0xFF4A3B6B),
    Color(0xFFC9B8F0),
    Color(0xFFF0EAF9),
  );

  static const all = [buttercream, blush, sky, peach, mint, lavender];
}

/// ─── Create Reminder Screen ─── Premium redesign ───
class CreateReminderScreen extends ConsumerStatefulWidget {
  final String recipientId;
  final String recipientName;

  const CreateReminderScreen({
    super.key,
    required this.recipientId,
    required this.recipientName,
  });

  @override
  ConsumerState<CreateReminderScreen> createState() =>
      _CreateReminderScreenState();
}

class _CreateReminderScreenState extends ConsumerState<CreateReminderScreen>
    with TickerProviderStateMixin {
  AppStrings get s => S(ref);
  final _contentController = TextEditingController();
  final NoteColor _selectedColor = NoteColor.blush;

  @override
  void dispose() {
    _contentController.dispose();
    super.dispose();
  }

  bool get _canSend => _contentController.text.trim().isNotEmpty;

  String _colorToHex(Color color) {
    final r = (color.r * 255).round().toRadixString(16).padLeft(2, '0');
    final g = (color.g * 255).round().toRadixString(16).padLeft(2, '0');
    final b = (color.b * 255).round().toRadixString(16).padLeft(2, '0');
    return '#${r.toUpperCase()}${g.toUpperCase()}${b.toUpperCase()}';
  }

  void _handleContinue() {
    if (!_canSend) return;
    HapticFeedback.mediumImpact();

    final draft = ref.read(reminderDraftProvider.notifier);
    draft.setRecipient(widget.recipientId, widget.recipientName);
    draft.setContent(_contentController.text.trim());
    draft.setBackgroundColor(_colorToHex(_selectedColor.color));
    context.push('/time-picker');
  }

  // ─── BUILD ───────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader()
                .animate()
                .fadeIn(duration: 350.ms)
                .slideY(begin: -0.1, end: 0, duration: 350.ms),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    _buildNoteCard()
                        .animate()
                        .fadeIn(delay: 120.ms, duration: 500.ms)
                        .scale(
                          begin: const Offset(0.95, 0.95),
                          end: const Offset(1, 1),
                          duration: 500.ms,
                          curve: Curves.easeOutBack,
                        ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
            _buildSendButton()
                .animate()
                .fadeIn(delay: 550.ms, duration: 400.ms)
                .slideY(begin: 0.3, end: 0, duration: 400.ms),
          ],
        ),
      ),
    );
  }

  // ─── HEADER ──────────────────────────────────────────────
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 16, 0),
      child: Row(
        children: [
          // Icon
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.primary.withValues(alpha: 0.2),
                  AppColors.gradientCoral.withValues(alpha: 0.15),
                ],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.edit_note_rounded,
              color: AppColors.primary,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.createReminder,
                  style: AppTypography.titleLarge.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  s.sendLoveThroughMsg,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textTertiary,
                  ),
                ),
              ],
            ),
          ),
          Material(
            color: Colors.transparent,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => Navigator.pop(context),
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.surface,
                  border: Border.all(color: AppColors.divider.withValues(alpha: 0.3)),
                ),
                child: const Icon(
                  Icons.close_rounded,
                  color: AppColors.textSecondary,
                  size: 20,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── NOTE CARD ───────────────────────────────────────────
  Widget _buildNoteCard() {
    // Shadow wrapper (not animated to avoid color lerp assertion)
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Color.fromRGBO(
              (_selectedColor.accentColor.r * 255).round(),
              (_selectedColor.accentColor.g * 255).round(),
              (_selectedColor.accentColor.b * 255).round(),
              0.35,
            ),
            blurRadius: 40,
            offset: const Offset(0, 16),
          ),
          BoxShadow(
            color: Color.fromRGBO(
              (_selectedColor.accentColor.r * 255).round(),
              (_selectedColor.accentColor.g * 255).round(),
              (_selectedColor.accentColor.b * 255).round(),
              0.15,
            ),
            blurRadius: 80,
            offset: const Offset(0, 30),
          ),
        ],
      ),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOut,
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 280),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_selectedColor.color, _selectedColor.gradientEnd],
          ),
          borderRadius: BorderRadius.circular(28),
        ),
        child: Stack(
          children: [
            // Subtle paper texture lines
            Positioned.fill(
              child: CustomPaint(
                painter: _PaperLinesPainter(
                  lineColor: Color.fromRGBO(
                    (_selectedColor.textColor.r * 255).round(),
                    (_selectedColor.textColor.g * 255).round(),
                    (_selectedColor.textColor.b * 255).round(),
                    0.04,
                  ),
                ),
              ),
            ),

            // Fold corner decoration
            Positioned(
              top: 0,
              right: 0,
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: [
                      Color.fromRGBO(
                        (AppColors.background.r * 255).round(),
                        (AppColors.background.g * 255).round(),
                        (AppColors.background.b * 255).round(),
                        0.12,
                      ),
                      Colors.transparent,
                    ],
                  ),
                  borderRadius: const BorderRadius.only(
                    topRight: Radius.circular(28),
                    bottomLeft: Radius.circular(28),
                  ),
                ),
              ),
            ),

            // Text input
            Padding(
              padding: EdgeInsets.fromLTRB(28, 28, 28, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // "To:" label showing selected recipient
                  Text(
                    SG.sendToName(widget.recipientName.toUpperCase()),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color.fromRGBO(
                        (_selectedColor.textColor.r * 255).round(),
                        (_selectedColor.textColor.g * 255).round(),
                        (_selectedColor.textColor.b * 255).round(),
                        0.35,
                      ),
                      letterSpacing: 1.2,
                    ),
                  ),
                  SizedBox(height: 12),
                  TextField(
                    controller: _contentController,
                    style: TextStyle(
                      fontSize: 24,
                      color: _selectedColor.textColor,
                      fontWeight: FontWeight.w500,
                      height: 1.5,
                    ),
                    decoration: InputDecoration(
                      hintText: SG.reminderHint,
                      hintStyle: TextStyle(
                        fontSize: 24,
                        color: Color.fromRGBO(
                          (_selectedColor.textColor.r * 255).round(),
                          (_selectedColor.textColor.g * 255).round(),
                          (_selectedColor.textColor.b * 255).round(),
                          0.25,
                        ),
                        fontWeight: FontWeight.w400,
                      ),
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                    ),
                    maxLines: null,
                    minLines: 6,
                    onChanged: (_) => setState(() {}),
                  ),
                ],
              ),
            ),

            // Decorative sparkle
            Positioned(
              bottom: 12,
              right: 16,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 400),
                opacity: _contentController.text.isNotEmpty ? 1.0 : 0.4,
                child: Icon(
                  Icons.auto_awesome,
                  color: Color.fromRGBO(
                    (_selectedColor.textColor.r * 255).round(),
                    (_selectedColor.textColor.g * 255).round(),
                    (_selectedColor.textColor.b * 255).round(),
                    0.25,
                  ),
                  size: 28,
                ),
              ),
            ),

            // Character count
            Positioned(
              bottom: 12,
              left: 28,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 300),
                opacity: _contentController.text.isNotEmpty ? 0.6 : 0.0,
                child: Text(
                  '${_contentController.text.length}/200',
                  style: TextStyle(
                    fontSize: 11,
                    color: Color.fromRGBO(
                      (_selectedColor.textColor.r * 255).round(),
                      (_selectedColor.textColor.g * 255).round(),
                      (_selectedColor.textColor.b * 255).round(),
                      0.3,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }



  // ─── SEND BUTTON ─────────────────────────────────────────
  Widget _buildSendButton() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: GestureDetector(
        onTap: _canSend ? _handleContinue : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          width: double.infinity,
          height: 58,
          decoration: BoxDecoration(
            gradient:
                _canSend
                    ? const LinearGradient(
                      colors: [AppColors.primary, AppColors.gradientCoral],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    )
                    : null,
            color: _canSend ? null : AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            boxShadow:
                _canSend
                    ? [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.35),
                        blurRadius: 20,
                        offset: Offset(0, 8),
                      ),
                    ]
                    : [],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedDefaultTextStyle(
                duration: Duration(milliseconds: 200),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                  color:
                      _canSend
                          ? AppColors.textOnPrimary
                          : AppColors.textTertiary,
                ),
                child: Text(SG.continueText),
              ),
              const SizedBox(width: 8),
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color:
                      _canSend
                          ? Colors.white.withValues(alpha: 0.2)
                          : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.arrow_forward_rounded,
                  color:
                      _canSend
                          ? AppColors.textOnPrimary
                          : AppColors.textTertiary,
                  size: 18,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Custom painter for subtle paper-line effect on the note card
class _PaperLinesPainter extends CustomPainter {
  final Color lineColor;
  _PaperLinesPainter({required this.lineColor});

  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = lineColor
          ..strokeWidth = 0.8;

    const spacing = 32.0;
    for (double y = 72; y < size.height - 16; y += spacing) {
      canvas.drawLine(Offset(28, y), Offset(size.width - 28, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _PaperLinesPainter old) =>
      old.lineColor != lineColor;
}
