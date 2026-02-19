import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/reminder_draft_provider.dart';
import '../../../../core/l10n/app_strings.dart';

/// Message Composer Screen - Soạn Lời Nhắc Cute
/// Reference: design_by_googlestich/soạn_lời_nhắc_cute
/// Connected to ReminderDraft provider for template, font, and color selection
class MessageComposerScreen extends ConsumerStatefulWidget {
  const MessageComposerScreen({super.key});

  @override
  ConsumerState<MessageComposerScreen> createState() =>
      _MessageComposerScreenState();
}

class _MessageComposerScreenState extends ConsumerState<MessageComposerScreen> {
  AppStrings get s => S(ref);
  final TextEditingController _messageController = TextEditingController();
  int _selectedFontIndex = 0;
  String? _selectedSticker;
  bool _showStickerPicker = false;

  // Default paper color: Pink
  static const Color _noteColor = Color(0xFFFFB5BA);
  static const String _noteColorHex = '#FFB5BA';

  // Full template list from features.md §2.2
  List<Map<String, String>> get _templates => [
    {'emoji': '💊', 'text': s.takeMedicine},
    {'emoji': '🍱', 'text': s.eatLunch},
    {'emoji': '😴', 'text': s.sleepEarly},
    {'emoji': '🚗', 'text': s.pickUp},
    {'emoji': '📞', 'text': s.callMom},
    {'emoji': '💧', 'text': s.drinkWater},
    {'emoji': '🏃', 'text': s.exercise},
    {'emoji': '📚', 'text': s.study},
  ];

  // Font options from features.md §2.2
  List<Map<String, dynamic>> get _fonts => [
    {
      'name': s.fontDefault,
      'family': 'default',
      'style': FontStyle.normal,
      'weight': FontWeight.w500,
    },
    {
      'name': s.fontHandwritten,
      'family': 'handwriting',
      'style': FontStyle.italic,
      'weight': FontWeight.w400,
    },
    {
      'name': s.fontBold,
      'family': 'bold',
      'style': FontStyle.normal,
      'weight': FontWeight.w900,
    },
    {
      'name': 'Cute',
      'family': 'cute',
      'style': FontStyle.normal,
      'weight': FontWeight.w300,
    },
  ];

  // Sticker/emoji collection for reminders
  static const List<String> _stickers = [
    '💧',
    '💊',
    '🏃',
    '📚',
    '😴',
    '🍱',
    '📞',
    '🚗',
    '🧘',
    '☕',
    '🦷',
    '🧹',
    '🎯',
    '🔥',
    '⭐',
    '💪',
    '🌟',
    '✨',
    '❤️',
    '🎉',
    '🌈',
    '🐱',
    '🐶',
    '🌸',
  ];

  @override
  void initState() {
    super.initState();
    final draft = ref.read(reminderDraftProvider);
    _messageController.text = draft.content ?? '';
    _selectedSticker = draft.sticker;
    // Restore selected font
    final fontIdx = _fonts.indexWhere((f) => f['family'] == draft.fontFamily);
    if (fontIdx >= 0) _selectedFontIndex = fontIdx;
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  void _handleNext() {
    final notifier = ref.read(reminderDraftProvider.notifier);
    notifier.setContent(_messageController.text);
    notifier.setBackgroundColor(_noteColorHex);
    notifier.setFontFamily(_fonts[_selectedFontIndex]['family']);
    notifier.setSticker(_selectedSticker);
    context.push('/time-picker');
  }

  TextStyle _currentFontStyle() {
    final font = _fonts[_selectedFontIndex];
    return TextStyle(
      color: Colors.black87,
      fontSize: 28,
      fontWeight: font['weight'] as FontWeight,
      fontStyle: font['style'] as FontStyle,
    );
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
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildNoteCard(),
                    const SizedBox(height: 24),
                    _buildTemplates(),
                    const SizedBox(height: 16),
                    _buildFontPicker(),
                    const SizedBox(height: 16),
                    if (_showStickerPicker) _buildStickerPicker(),
                  ],
                ),
              ),
            ),
            _buildBottomToolbar(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: EdgeInsets.all(16),
      child: Row(
        children: [
          IconButton(
            icon: Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => context.pop(),
          ),
          Expanded(
            child: Center(
              child: Text(
                s.composeReminder,
                style: AppTypography.titleLarge.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          ElevatedButton(
            onPressed: _handleNext,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            child: Text(SG.nextStep),
          ),
        ],
      ),
    );
  }

  Widget _buildNoteCard() {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: double.infinity,
          height: 300,
          decoration: BoxDecoration(
            color: _noteColor,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Stack(
            children: [
              // Tape decoration
              Positioned(
                top: -10,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    width: 80,
                    height: 24,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
              // Text field with selected font
              Padding(
                padding: EdgeInsets.fromLTRB(24, 40, 24, 24),
                child: TextField(
                  controller: _messageController,
                  maxLines: null,
                  style: _currentFontStyle(),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    hintText: SG.typeReminder,
                    hintStyle: _currentFontStyle().copyWith(
                      color: Colors.black38,
                    ),
                  ),
                ),
              ),
              // Timestamp
              Positioned(
                bottom: 16,
                right: 24,
                child: Text(
                  SG.now,
                  style: TextStyle(
                    color: Colors.black45,
                    fontSize: 14,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ],
          ),
        ),
        // Sticker decoration (dynamic or default)
        Positioned(
          top: -20,
          right: -10,
          child: GestureDetector(
            onTap:
                () => setState(() => _showStickerPicker = !_showStickerPicker),
            child: SizedBox(
              width: 64,
              height: 80,
              child:
                  _selectedSticker != null
                      ? Text(
                        _selectedSticker!,
                        style: const TextStyle(fontSize: 48),
                        textAlign: TextAlign.center,
                      )
                      : Icon(
                        Icons.local_drink,
                        color: Colors.lightBlue.shade200,
                        size: 48,
                      ),
            ),
          ),
        ),
        // Second sticker (bottom-left) if one is selected
        if (_selectedSticker != null)
          Positioned(
            bottom: -12,
            left: 12,
            child: Transform.rotate(
              angle: -0.2,
              child: Text(
                _selectedSticker!,
                style: const TextStyle(fontSize: 32),
              ),
            ),
          ),
      ],
    );
  }

  /// Quick templates from features.md
  Widget _buildTemplates() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          s.quickTemplates,
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children:
              _templates.map((t) {
                final isSelected = _messageController.text == t['text'];
                return GestureDetector(
                  onTap: () {
                    setState(() => _messageController.text = t['text']!);
                    ref
                        .read(reminderDraftProvider.notifier)
                        .setTemplate(t['text']!);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color:
                          isSelected
                              ? AppColors.primary.withValues(alpha: 0.3)
                              : AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border:
                          isSelected
                              ? Border.all(color: AppColors.primary, width: 1.5)
                              : null,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(t['emoji']!, style: const TextStyle(fontSize: 16)),
                        const SizedBox(width: 6),
                        Text(
                          t['text']!,
                          style: TextStyle(
                            color:
                                isSelected ? AppColors.primary : Colors.white,
                            fontWeight:
                                isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
        ),
      ],
    );
  }

  /// Font picker - features.md §2.2
  Widget _buildFontPicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          s.fontSection,
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 44,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: _fonts.length,
            itemBuilder: (context, index) {
              final font = _fonts[index];
              final isSelected = _selectedFontIndex == index;
              return GestureDetector(
                onTap: () => setState(() => _selectedFontIndex = index),
                child: Container(
                  margin: const EdgeInsets.only(right: 10),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color:
                        isSelected
                            ? Colors.white.withValues(alpha: 0.15)
                            : AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border:
                        isSelected
                            ? Border.all(color: Colors.white, width: 1.5)
                            : null,
                  ),
                  child: Text(
                    font['name'] as String,
                    style: TextStyle(
                      color:
                          isSelected ? Colors.white : AppColors.textSecondary,
                      fontWeight: font['weight'] as FontWeight,
                      fontStyle: font['style'] as FontStyle,
                      fontSize: 14,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }



  Widget _buildBottomToolbar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.1))),
      ),
      child: Row(
        children: [
          _toolbarIcon(Icons.palette, Colors.red, true),
          const SizedBox(width: 16),
          _toolbarIcon(Icons.text_fields, AppColors.textSecondary, false),
          const SizedBox(width: 16),
          _toolbarIcon(
            Icons.emoji_emotions_outlined,
            _showStickerPicker ? AppColors.primary : AppColors.textSecondary,
            _showStickerPicker,
            onTap:
                () => setState(() => _showStickerPicker = !_showStickerPicker),
          ),
          const Spacer(),
          _toolbarIcon(Icons.more_horiz, AppColors.textSecondary, false),
        ],
      ),
    );
  }

  Widget _toolbarIcon(
    IconData icon,
    Color color,
    bool active, {
    VoidCallback? onTap,
  }) {
    if (active) {
      return GestureDetector(
        onTap: onTap,
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.2),
            shape: BoxShape.circle,
          ),
          child: Stack(
            children: [
              Center(child: Icon(icon, color: color, size: 24)),
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }
    return GestureDetector(
      onTap: onTap,
      child: Icon(icon, color: color, size: 24),
    );
  }

  /// Sticker/Emoji picker grid
  Widget _buildStickerPicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'STICKER',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                letterSpacing: 1,
              ),
            ),
            const Spacer(),
            if (_selectedSticker != null)
              GestureDetector(
                onTap: () => setState(() => _selectedSticker = null),
                child: Text(
                  s.removeSticker,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 6,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
          ),
          itemCount: _stickers.length,
          itemBuilder: (context, index) {
            final sticker = _stickers[index];
            final isSelected = _selectedSticker == sticker;
            return GestureDetector(
              onTap: () {
                setState(() {
                  _selectedSticker = isSelected ? null : sticker;
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                decoration: BoxDecoration(
                  color:
                      isSelected
                          ? AppColors.primary.withValues(alpha: 0.3)
                          : AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border:
                      isSelected
                          ? Border.all(color: AppColors.primary, width: 2)
                          : null,
                ),
                child: Center(
                  child: AnimatedScale(
                    scale: isSelected ? 1.2 : 1.0,
                    duration: const Duration(milliseconds: 200),
                    child: Text(sticker, style: const TextStyle(fontSize: 28)),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
