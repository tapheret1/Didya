import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../data/reminder_draft_provider.dart';
import '../../../../core/l10n/app_strings.dart';

/// Time Picker Screen - Cài đặt thời gian & deadline
/// Reference: design_by_googlestich/cài_đặt_thời_gian_&_deadline
class TimePickerScreen extends ConsumerStatefulWidget {
  const TimePickerScreen({super.key});

  @override
  ConsumerState<TimePickerScreen> createState() => _TimePickerScreenState();
}

class _TimePickerScreenState extends ConsumerState<TimePickerScreen> {
  AppStrings get s => S(ref);
  bool _sendNow = true;
  int _selectedDeadline = 0; // 0 = +30 phút

  // Date/time wheel values
  late List<String> _days;
  final List<String> _hours = List.generate(
    24,
    (i) => i.toString().padLeft(2, '0'),
  );
  final List<String> _minutes = ['00', '15', '30', '45'];

  int _selectedDayIndex = 0;
  late int _selectedHourIndex;
  int _selectedMinuteIndex = 0;

  @override
  void initState() {
    super.initState();
    // Default to the next full hour
    final nextHour = (DateTime.now().hour + 1) % 24;
    _selectedHourIndex = nextHour;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _buildDaysList();
  }

  void _buildDaysList() {
    final now = DateTime.now();
    _days = [];
    for (int i = 0; i < 7; i++) {
      final day = now.add(Duration(days: i));
      if (i == 0) {
        _days.add(s.todayLabel);
      } else if (i == 1) {
        _days.add(s.tomorrowLabel);
      } else {
        final weekdays = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];
        _days.add('${weekdays[day.weekday - 1]} ${day.day}/${day.month}');
      }
    }
  }

  /// Calculate the actual scheduled DateTime from wheel picker values
  DateTime _getScheduledDateTime() {
    final now = DateTime.now();
    final targetDay = now.add(Duration(days: _selectedDayIndex));
    final hour = int.parse(_hours[_selectedHourIndex]);
    final minute = int.parse(_minutes[_selectedMinuteIndex]);
    return DateTime(
      targetDay.year,
      targetDay.month,
      targetDay.day,
      hour,
      minute,
    );
  }

  /// Calculate deadline based on selected option
  DateTime _getDeadline() {
    final baseTime = _sendNow ? DateTime.now() : _getScheduledDateTime();
    switch (_selectedDeadline) {
      case 0:
        return baseTime.add(const Duration(minutes: 30));
      case 1:
        return baseTime.add(const Duration(hours: 1));
      case 2: // Hết hôm nay
        return DateTime(baseTime.year, baseTime.month, baseTime.day, 23, 59);
      case 3: // Ngày mai
        final tomorrow = baseTime.add(const Duration(days: 1));
        return DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 23, 59);
      default:
        return baseTime.add(const Duration(hours: 24));
    }
  }

  void _handleContinue() {
    final draft = ref.read(reminderDraftProvider.notifier);

    // Set send time
    if (_sendNow) {
      draft.setSendNow(true);
    } else {
      final scheduledTime = _getScheduledDateTime();
      // Validate: scheduled time must be in the future
      if (!scheduledTime.isAfter(DateTime.now())) {
        HapticFeedback.heavyImpact();
        AppSnackbar.showError(
          context,
          'Thời gian hẹn phải ở tương lai! Hãy chọn giờ sau thời điểm hiện tại.',
        );
        return;
      }
      draft.setScheduledAt(scheduledTime);
    }

    // Set deadline
    draft.setDeadline(_getDeadline());

    // Navigate to confirm screen
    context.push('/confirm-send');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildProgressDots(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _buildSendTimeSection(),
                    const SizedBox(height: 24),
                    _buildDeadlineSection(),
                  ],
                ),
              ),
            ),
            _buildContinueButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => context.pop(),
          ),
          Expanded(
            child: Center(
              child: Text(
                s.timePickerTitle,
                style: AppTypography.titleLarge.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 48), // Balance for back button
        ],
      ),
    );
  }

  Widget _buildProgressDots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(5, (index) {
        final isActive = index <= 2; // Third step active
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: index == 2 ? 24 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: isActive ? Colors.red : Colors.grey.shade600,
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }

  Widget _buildSendTimeSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.send, color: Colors.red, size: 20),
              const SizedBox(width: 8),
              Text(
                s.whenToSend,
                style: AppTypography.titleMedium.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Send now / Schedule toggle
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _sendNow = true),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color:
                            _sendNow ? AppColors.surface : Colors.transparent,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            s.sendNow,
                            style: TextStyle(
                              color:
                                  _sendNow
                                      ? Colors.white
                                      : AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Text('⚡', style: TextStyle(fontSize: 14)),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _sendNow = false),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color:
                            !_sendNow ? AppColors.surface : Colors.transparent,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            s.scheduleTime,
                            style: TextStyle(
                              color:
                                  !_sendNow
                                      ? Colors.white
                                      : AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Text('📅', style: TextStyle(fontSize: 14)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Time picker (only if schedule selected)
          if (!_sendNow) ...[
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  // Day wheel
                  Expanded(
                    flex: 2,
                    child: _buildWheelPicker(
                      _days,
                      _selectedDayIndex,
                      (i) => setState(() => _selectedDayIndex = i),
                    ),
                  ),
                  // Hour wheel
                  Expanded(
                    child: _buildWheelPicker(
                      _hours,
                      _selectedHourIndex,
                      (i) => setState(() => _selectedHourIndex = i),
                    ),
                  ),
                  const Text(
                    ':',
                    style: TextStyle(color: Colors.white, fontSize: 20),
                  ),
                  // Minute wheel
                  Expanded(
                    child: _buildWheelPicker(
                      _minutes,
                      _selectedMinuteIndex,
                      (i) => setState(() => _selectedMinuteIndex = i),
                    ),
                  ),
                ],
              ),
            ),
            // Preview scheduled time
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.schedule, color: Colors.blue, size: 16),
                  SizedBox(width: 8),
                  Text(
                    SG.willSendAt(_hours[_selectedHourIndex], _minutes[_selectedMinuteIndex], _days[_selectedDayIndex]),
                    style: const TextStyle(color: Colors.blue, fontSize: 13),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildWheelPicker(
    List<String> items,
    int selectedIndex,
    Function(int) onChanged,
  ) {
    return SizedBox(
      height: 80,
      child: ListWheelScrollView.useDelegate(
        itemExtent: 40,
        perspective: 0.005,
        diameterRatio: 1.5,
        physics: const FixedExtentScrollPhysics(),
        controller: FixedExtentScrollController(initialItem: selectedIndex),
        onSelectedItemChanged: onChanged,
        childDelegate: ListWheelChildBuilderDelegate(
          childCount: items.length,
          builder: (context, index) {
            final isSelected = index == selectedIndex;
            return Center(
              child: Text(
                items[index],
                style: TextStyle(
                  color: isSelected ? Colors.white : AppColors.textSecondary,
                  fontSize: isSelected ? 18 : 14,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildDeadlineSection() {
    final deadlines = [
      (s.plus30min, '🔥'),
      (s.plus1hour, null),
      (s.endOfToday, null),
      (s.tomorrowLabel, null),
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.timer, color: Colors.red, size: 20),
              const SizedBox(width: 8),
              Text(
                s.deadlineTitle,
                style: AppTypography.titleMedium.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: List.generate(deadlines.length, (index) {
              final (label, emoji) = deadlines[index];
              final isSelected = _selectedDeadline == index;
              return GestureDetector(
                onTap: () => setState(() => _selectedDeadline = index),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.red : AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        label,
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.white70,
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                      if (emoji != null) ...[
                        const SizedBox(width: 4),
                        Text(emoji),
                      ],
                    ],
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 16),
          // Deadline preview
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.red.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.timer, color: Colors.red, size: 18),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        SG.deadlinePreview(_getDeadlinePreview()),
                        style: TextStyle(
                          color: Colors.red.shade200,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        s.widgetTurnsRed,
                        style: TextStyle(
                          color: Colors.red.shade300,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getDeadlinePreview() {
    final deadline = _getDeadline();
    final h = deadline.hour.toString().padLeft(2, '0');
    final m = deadline.minute.toString().padLeft(2, '0');
    final now = DateTime.now();
    if (deadline.day == now.day) return SG.todayAtTime('$h:$m');
    if (deadline.day == now.day + 1) return SG.tomorrowAtTime('$h:$m');
    return '$h:$m ${deadline.day}/${deadline.month}';
  }

  Widget _buildContinueButton() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: ElevatedButton(
        onPressed: _handleContinue,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.red,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          minimumSize: const Size(double.infinity, 56),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              s.continueBtn,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            SizedBox(width: 8),
            Icon(Icons.arrow_forward),
          ],
        ),
      ),
    );
  }
}
