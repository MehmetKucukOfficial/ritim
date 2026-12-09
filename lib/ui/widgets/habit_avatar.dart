import 'package:flutter/material.dart';

import '../../domain/habit.dart';

/// Alışkanlığın emoji simgesi. Liste ile detay sayfası arasında Hero
/// animasyonuyla "uçar".
class HabitAvatar extends StatelessWidget {
  const HabitAvatar({super.key, required this.habit, this.size = 48});

  final Habit habit;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = Color(habit.colorValue);
    return Hero(
      tag: 'habit-avatar-${habit.id}',
      child: Material(
        type: MaterialType.transparency,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withValues(alpha: 0.18),
          ),
          child: Text(habit.emoji, style: TextStyle(fontSize: size * 0.5)),
        ),
      ),
    );
  }
}
