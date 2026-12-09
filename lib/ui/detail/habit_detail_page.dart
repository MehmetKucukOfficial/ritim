import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/habits_bloc.dart';
import '../../core/date_utils.dart';
import '../../core/theme.dart';
import '../../domain/habit.dart';
import '../../domain/habit_stats.dart';
import '../editor/habit_editor_page.dart';
import '../widgets/habit_avatar.dart';
import 'habit_heatmap.dart';

class HabitDetailPage extends StatelessWidget {
  const HabitDetailPage({super.key, required this.habitId});

  final String habitId;

  static Route<void> route(String habitId) => MaterialPageRoute<void>(
        builder: (_) => HabitDetailPage(habitId: habitId),
      );

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<HabitsBloc>();
    final today = bloc.today();

    return BlocSelector<HabitsBloc, HabitsState, Habit?>(
      selector: (state) => state.byId(habitId),
      builder: (context, habit) {
        // Silindikten sonra sayfa kapanırken kısa bir an boş kalır.
        if (habit == null) return const Scaffold();

        final theme = Theme.of(context);
        final color = Color(habit.colorValue);
        final doneToday = habit.isDoneOn(today);

        return Scaffold(
          appBar: AppBar(
            actions: [
              IconButton(
                tooltip: 'Düzenle',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => Navigator.of(context)
                    .push(HabitEditorPage.route(habit: habit)),
              ),
              IconButton(
                tooltip: 'Sil',
                icon: const Icon(Icons.delete_outline_rounded),
                onPressed: () => _confirmDelete(context, habit),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
            children: [
              Center(child: HabitAvatar(habit: habit, size: 96)),
              const SizedBox(height: 16),
              Text(
                habit.name,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                '${formatShortTr(habit.createdAt)} tarihinden beri',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      emoji: '🔥',
                      label: 'Güncel seri',
                      value: HabitStats.currentStreak(habit, today),
                      suffix: ' gün',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      emoji: '🏆',
                      label: 'En uzun seri',
                      value: HabitStats.longestStreak(habit),
                      suffix: ' gün',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      emoji: '📈',
                      label: 'Son 30 gün',
                      value:
                          (HabitStats.completionRate(habit, today) * 100).round(),
                      prefix: '%',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              Text('Son 16 hafta', style: theme.textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(
                'Geçmiş bir günü işaretlemek ya da geri almak için kutuya dokun.',
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 16),
              HabitHeatmap(
                habit: habit,
                today: today,
                color: color,
                onDayTap: (day) {
                  HapticFeedback.selectionClick();
                  bloc.add(HabitToggled(habit.id, day: day));
                },
              ),
              const SizedBox(height: 28),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: color,
                  foregroundColor: onColor(color),
                  minimumSize: const Size.fromHeight(52),
                ),
                onPressed: () {
                  HapticFeedback.lightImpact();
                  bloc.add(HabitToggled(habit.id));
                },
                icon: Icon(doneToday ? Icons.undo_rounded : Icons.check_rounded),
                label: Text(
                  doneToday ? 'Bugünü geri al' : 'Bugün tamamlandı olarak işaretle',
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _confirmDelete(BuildContext context, Habit habit) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Silinsin mi?'),
        content: Text('"${habit.name}" ve tüm geçmişi kalıcı olarak silinecek.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    context.read<HabitsBloc>().add(HabitDeleted(habit.id));
    Navigator.of(context).pop();
  }
}

/// Sayısı sıfırdan hedef değere doğru sayarak beliren istatistik kartı.
class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.emoji,
    required this.label,
    required this.value,
    this.prefix = '',
    this.suffix = '',
  });

  final String emoji;
  final String label;
  final int value;
  final String prefix;
  final String suffix;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 20)),
          const SizedBox(height: 8),
          TweenAnimationBuilder<int>(
            tween: IntTween(begin: 0, end: value),
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeOutCubic,
            builder: (context, v, _) => Text(
              '$prefix$v$suffix',
              style: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
