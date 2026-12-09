import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/habits_bloc.dart';
import '../../domain/habit.dart';
import '../../domain/habit_stats.dart';
import '../detail/habit_detail_page.dart';
import '../widgets/habit_avatar.dart';
import 'completion_button.dart';

class HabitTile extends StatelessWidget {
  const HabitTile({super.key, required this.habit, required this.today});

  final Habit habit;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final done = habit.isDoneOn(today);
    final streak = HabitStats.currentStreak(habit, today);

    return Material(
      color: theme.colorScheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context).push(HabitDetailPage.route(habit.id)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
          child: Row(
            children: [
              HabitAvatar(habit: habit),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      habit.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      child: Text(
                        streak > 0 ? '🔥 $streak gün seri' : 'Seriyi bugün başlat',
                        key: ValueKey(streak),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              CompletionButton(
                done: done,
                color: Color(habit.colorValue),
                label: habit.name,
                onPressed: () {
                  HapticFeedback.lightImpact();
                  context.read<HabitsBloc>().add(HabitToggled(habit.id));
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
