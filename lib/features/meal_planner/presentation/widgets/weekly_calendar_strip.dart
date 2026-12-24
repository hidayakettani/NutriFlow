import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/date_formatter.dart';

/// Dynamic Monday–Sunday weekly selector strip with week navigation controls.
class WeeklyCalendarStrip extends StatelessWidget {
  const WeeklyCalendarStrip({
    super.key,
    required this.weekDays,
    required this.selectedDate,
    required this.today,
    required this.onSelectDate,
    required this.onPreviousWeek,
    required this.onNextWeek,
    required this.onGoToToday,
    this.compact = false,
  });

  final List<DateTime> weekDays;
  final DateTime selectedDate;
  final DateTime today;
  final ValueChanged<DateTime> onSelectDate;
  final VoidCallback onPreviousWeek;
  final VoidCallback onNextWeek;
  final VoidCallback onGoToToday;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = context.nfColors;
    final showTodayButton = !DateFormatter.isSameDay(selectedDate, today);

    return Column(
      crossAxisAlignment:
          compact ? CrossAxisAlignment.start : CrossAxisAlignment.end,
      children: [
        // Week range + prev/next + return to today controls
        Wrap(
          spacing: 4,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (showTodayButton)
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: ActionChip(
                  visualDensity: VisualDensity.compact,
                  avatar: Icon(Icons.today_rounded, size: 14, color: colors.forest),
                  label: const Text(AppStrings.backToToday),
                  onPressed: onGoToToday,
                ),
              ),
            Text(
              DateFormatter.formatWeekRange(weekDays.first),
              style: context.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
            IconButton(
              tooltip: AppStrings.previousWeek,
              visualDensity: VisualDensity.compact,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              padding: EdgeInsets.zero,
              icon: Icon(Icons.chevron_left_rounded, color: colors.textPrimary),
              onPressed: onPreviousWeek,
            ),
            IconButton(
              tooltip: AppStrings.nextWeek,
              visualDensity: VisualDensity.compact,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              padding: EdgeInsets.zero,
              icon: Icon(Icons.chevron_right_rounded, color: colors.textPrimary),
              onPressed: onNextWeek,
            ),
          ],
        ),
        const SizedBox(height: 6),
        // 7-day strip (scrollable on narrow viewports so it never overflows)
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: AppRadii.cardRadius,
            border: Border.all(color: colors.border.withValues(alpha: 0.75)),
          ),
          child: Row(
            mainAxisSize: compact ? MainAxisSize.max : MainAxisSize.min,
            children: [
              for (final day in weekDays)
                compact
                    ? Expanded(
                        child: _DayPill(
                          date: day,
                          selected: DateFormatter.isSameDay(day, selectedDate),
                          isToday: DateFormatter.isSameDay(day, today),
                          compact: true,
                          onTap: () => onSelectDate(day),
                        ),
                      )
                    : _DayPill(
                        date: day,
                        selected: DateFormatter.isSameDay(day, selectedDate),
                        isToday: DateFormatter.isSameDay(day, today),
                        compact: false,
                        onTap: () => onSelectDate(day),
                      ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DayPill extends StatelessWidget {
  const _DayPill({
    required this.date,
    required this.selected,
    required this.isToday,
    required this.compact,
    required this.onTap,
  });

  final DateTime date;
  final bool selected;
  final bool isToday;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.nfColors;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: compact ? 1 : 2),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        width: compact ? null : 58,
        decoration: BoxDecoration(
          color: selected ? colors.forest : Colors.transparent,
          borderRadius: AppRadii.buttonRadius,
        ),
        child: InkWell(
          borderRadius: AppRadii.buttonRadius,
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(
              vertical: compact ? 8 : 10,
              horizontal: compact ? 2 : 6,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  DateFormatter.weekdayShort(date),
                  style: context.textTheme.bodySmall?.copyWith(
                    color: selected ? colors.onForest.withValues(alpha: 0.9) : colors.textSecondary,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    fontSize: compact ? 11 : 12,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${date.day}',
                  style: context.textTheme.titleMedium?.copyWith(
                    color: selected ? colors.onForest : colors.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: compact ? 15 : 17,
                  ),
                ),
                const SizedBox(height: 3),
                Container(
                  width: 5,
                  height: 5,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isToday
                        ? (selected ? colors.onForest : colors.terracotta)
                        : Colors.transparent,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
