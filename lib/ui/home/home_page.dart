import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/habits_bloc.dart';
import '../../core/date_utils.dart';
import '../editor/habit_editor_page.dart';
import '../widgets/progress_ring.dart';
import '../widgets/staggered_entrance.dart';
import 'habit_tile.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final today = context.read<HabitsBloc>().today();

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(HabitEditorPage.route()),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Yeni alışkanlık'),
      ),
      body: BlocBuilder<HabitsBloc, HabitsState>(
        builder: (context, state) {
          return CustomScrollView(
            slivers: [
              const SliverAppBar.large(title: Text('Ritim')),
              ...switch (state.status) {
                HabitsStatus.loading => [
                    const SliverFillRemaining(
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  ],
                HabitsStatus.failure => [
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: _Message(
                        emoji: '⚠️',
                        title: 'Veriler yüklenemedi',
                        body: 'Lütfen uygulamayı yeniden başlat.',
                        action: TextButton(
                          onPressed: () => context
                              .read<HabitsBloc>()
                              .add(const HabitsStarted()),
                          child: const Text('Tekrar dene'),
                        ),
                      ),
                    ),
                  ],
                HabitsStatus.ready when state.habits.isEmpty => [
                    const SliverFillRemaining(
                      hasScrollBody: false,
                      child: _Message(
                        emoji: '🌱',
                        title: 'Henüz alışkanlık yok',
                        body: 'Küçük bir adımla başla: ilk alışkanlığını ekle.',
                      ),
                    ),
                  ],
                HabitsStatus.ready => [
                    SliverToBoxAdapter(
                      child: _TodaySummary(
                        today: today,
                        done: state.doneOn(today),
                        total: state.habits.length,
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 112),
                      sliver: SliverList.separated(
                        itemCount: state.habits.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final habit = state.habits[index];
                          return StaggeredEntrance(
                            key: ValueKey(habit.id),
                            index: index,
                            child: HabitTile(habit: habit, today: today),
                          );
                        },
                      ),
                    ),
                  ],
              },
            ],
          );
        },
      ),
    );
  }
}

class _TodaySummary extends StatelessWidget {
  const _TodaySummary({
    required this.today,
    required this.done,
    required this.total,
  });

  final DateTime today;
  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final progress = total == 0 ? 0.0 : done / total;
    final headline = switch (done) {
      0 => 'Güne başlayalım',
      _ when done == total => 'Bugün tamam! 🎉',
      _ => 'İyi gidiyorsun',
    };

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: scheme.primaryContainer,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              ProgressRing(
                progress: progress,
                color: scheme.primary,
                size: 84,
                strokeWidth: 10,
                child: Text(
                  '%${(progress * 100).round()}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      formatLongTr(today),
                      style: theme.textTheme.labelLarge
                          ?.copyWith(color: scheme.onPrimaryContainer),
                    ),
                    const SizedBox(height: 4),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: Text(
                        headline,
                        key: ValueKey(headline),
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$done / $total tamamlandı',
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(color: scheme.onPrimaryContainer),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.emoji,
    required this.title,
    required this.body,
    this.action,
  });

  final String emoji;
  final String title;
  final String body;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0.4, end: 1),
            duration: const Duration(milliseconds: 700),
            curve: Curves.elasticOut,
            builder: (context, scale, child) =>
                Transform.scale(scale: scale, child: child),
            child: Text(emoji, style: const TextStyle(fontSize: 64)),
          ),
          const SizedBox(height: 16),
          Text(title, style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(
            body,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          if (action != null) ...[const SizedBox(height: 16), action!],
        ],
      ),
    );
  }
}
