import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../task/data/task_repository.dart';
import '../../../../core/l10n/app_strings.dart';

/// Send Buzz Screen - Gửi Buzz nhắc nhở
/// Redesigned to match app's pink/dark theme
class SendBuzzScreen extends ConsumerStatefulWidget {
  final String recipientName;
  final String recipientHandle;
  final String? taskId;

  const SendBuzzScreen({
    super.key,
    this.recipientName = 'Minh Anh',
    this.recipientHandle = '@minh_anh',
    this.taskId,
  });

  @override
  ConsumerState<SendBuzzScreen> createState() => _SendBuzzScreenState();
}

class _SendBuzzScreenState extends ConsumerState<SendBuzzScreen> {
  AppStrings get s => S(ref);
  int _selectedLevel = 1; // 0: Nhẹ nhàng, 1: Sôi nổi, 2: Chấn động
  bool _isSending = false;

  List<_BuzzLevel> get _buzzLevels => [
    _BuzzLevel(
      name: s.gentleLevel,
      icon: Icons.cloud_rounded,
      color: const Color(0xFF7EB8DA),
      description: s.gentleDesc,
    ),
    _BuzzLevel(
      name: s.livelyLevel,
      icon: Icons.local_fire_department_rounded,
      color: AppColors.primary,
      description: s.livelyDesc,
    ),
    _BuzzLevel(
      name: s.epicLevel,
      icon: Icons.bolt_rounded,
      color: const Color(0xFFFF5252),
      description: s.epicDesc,
    ),
  ];

  Future<void> _sendBuzz() async {
    if (_isSending) return;
    setState(() => _isSending = true);

    try {
      if (widget.taskId != null) {
        final taskRepo = ref.read(taskRepositoryProvider);
        await taskRepo.buzzTask(widget.taskId!, buzzLevel: _selectedLevel);
      }

      if (mounted) {
        Navigator.pop(context);
        AppSnackbar.showSuccess(context, SG.buzzedFriend(widget.recipientName));
      }
    } catch (e) {
      if (mounted) {
        AppSnackbar.showError(context, SG.genericError(e.toString()));
      }
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final selected = _buzzLevels[_selectedLevel];
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          s.buzzReminder,
          style: AppTypography.titleMedium.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: 24),
            // Title
            Text(
              s.buzzGently,
              style: AppTypography.headlineSmall.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 6),
            Text(
              SG.remindFriend(widget.recipientName),
              style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
            ),
            SizedBox(height: 32),

            // Buzz level selector
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(3, (index) {
                  final level = _buzzLevels[index];
                  final isSelected = _selectedLevel == index;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedLevel = index),
                    child: AnimatedContainer(
                      duration: Duration(milliseconds: 200),
                      child: Column(
                        children: [
                          // SG.selectLabel badge
                          AnimatedOpacity(
                            opacity: isSelected ? 1.0 : 0.0,
                            duration: const Duration(milliseconds: 200),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              margin: const EdgeInsets.only(bottom: 4),
                              decoration: BoxDecoration(
                                color: level.color,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                s.selectLabel,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          // Icon circle
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: isSelected ? 72 : 60,
                            height: isSelected ? 72 : 60,
                            decoration: BoxDecoration(
                              color:
                                  isSelected
                                      ? level.color.withValues(alpha: 0.2)
                                      : AppColors.surface,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color:
                                    isSelected
                                        ? level.color
                                        : AppColors.divider,
                                width: isSelected ? 2 : 1,
                              ),
                            ),
                            child: Icon(
                              level.icon,
                              color:
                                  isSelected
                                      ? level.color
                                      : AppColors.textTertiary,
                              size: isSelected ? 32 : 26,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            level.name,
                            style: TextStyle(
                              color:
                                  isSelected
                                      ? level.color
                                      : AppColors.textSecondary,
                              fontWeight:
                                  isSelected
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ),

            const SizedBox(height: 24),

            // Selected level description card
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: selected.color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: selected.color.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  Icon(selected.icon, color: selected.color, size: 28),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          selected.name,
                          style: TextStyle(
                            color: selected.color,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          selected.description,
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),
            // Send button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSending ? null : _sendBuzz,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: selected.color,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                    elevation: 6,
                    shadowColor: selected.color.withValues(alpha: 0.5),
                  ),
                  child:
                      _isSending
                          ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                          : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.send_rounded, size: 20),
                              const SizedBox(width: 8),
                              Text(
                                s.sendLabel,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Privacy note
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.shield_rounded,
                  color: AppColors.textTertiary,
                  size: 14,
                ),
                const SizedBox(width: 6),
                Text(
                  s.buzzDisclaimer,
                  style: TextStyle(color: AppColors.textTertiary, fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class _BuzzLevel {
  final String name;
  final IconData icon;
  final Color color;
  final String description;

  _BuzzLevel({
    required this.name,
    required this.icon,
    required this.color,
    required this.description,
  });
}

/// Helper function to show the buzz bottom sheet
void showSendBuzzSheet(
  BuildContext context, {
  String? recipientName,
  String? recipientHandle,
  String? taskId,
}) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    builder:
        (context) => SendBuzzScreen(
          recipientName: recipientName ?? SG.you,
          recipientHandle: recipientHandle ?? '@user',
          taskId: taskId,
        ),
  );
}
