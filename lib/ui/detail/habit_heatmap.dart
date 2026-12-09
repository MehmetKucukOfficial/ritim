import 'package:flutter/material.dart';

import '../../core/date_utils.dart';
import '../../domain/habit.dart';

/// GitHub katkı grafiği tarzında, son [weeks] haftayı gösteren ısı haritası.
/// Sütunlar haftalar, satırlar Pazartesi–Pazar günleridir.
class HabitHeatmap extends StatelessWidget {
  const HabitHeatmap({
    super.key,
    required this.habit,
    required this.today,
    required this.color,
    required this.onDayTap,
    this.weeks = 16,
  });

  final Habit habit;
  final DateTime today;
  final Color color;
  final ValueChanged<DateTime> onDayTap;
  final int weeks;

  static const _labelWidth = 32.0;
  static const _gap = 4.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final end = dateOnly(today);
    final start = addDays(end, -(end.weekday - 1) - 7 * (weeks - 1));

    return LayoutBuilder(
      builder: (context, constraints) {
        final available =
            constraints.maxWidth - _labelWidth - _gap * (weeks - 1);
        final cell = (available / weeks).clamp(8.0, 28.0);

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: _labelWidth,
              child: Column(
                children: [
                  for (var row = 0; row < 7; row++)
                    SizedBox(
                      height: cell + (row < 6 ? _gap : 0),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: row.isEven
                            ? Text(
                                trWeekdaysShort[row],
                                style: theme.textTheme.labelSmall,
                              )
                            : null,
                      ),
                    ),
                ],
              ),
            ),
            for (var column = 0; column < weeks; column++) ...[
              if (column > 0) const SizedBox(width: _gap),
              Column(
                children: [
                  for (var row = 0; row < 7; row++) ...[
                    if (row > 0) const SizedBox(height: _gap),
                    _cell(context, addDays(start, column * 7 + row), end, cell),
                  ],
                ],
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _cell(BuildContext context, DateTime day, DateTime end, double size) {
    final scheme = Theme.of(context).colorScheme;
    final isFuture = day.isAfter(end);
    final done = !isFuture && habit.isDoneOn(day);
    final isToday = day == end;

    final box = AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: isFuture
            ? Colors.transparent
            : done
                ? color
                : scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(size * 0.28),
        border: isToday ? Border.all(color: scheme.onSurface, width: 1.5) : null,
      ),
    );

    if (isFuture) return box;

    return Semantics(
      button: true,
      label: '${formatShortTr(day)}: ${done ? 'tamamlandı' : 'yapılmadı'}',
      child: GestureDetector(onTap: () => onDayTap(day), child: box),
    );
  }
}
