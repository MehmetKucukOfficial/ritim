import 'package:equatable/equatable.dart';

import '../domain/habit.dart';

enum HabitsStatus { loading, ready, failure }

final class HabitsState extends Equatable {
  const HabitsState({
    this.status = HabitsStatus.loading,
    this.habits = const [],
  });

  final HabitsStatus status;
  final List<Habit> habits;

  Habit? byId(String id) {
    for (final habit in habits) {
      if (habit.id == id) return habit;
    }
    return null;
  }

  int doneOn(DateTime day) => habits.where((h) => h.isDoneOn(day)).length;

  HabitsState copyWith({HabitsStatus? status, List<Habit>? habits}) =>
      HabitsState(
        status: status ?? this.status,
        habits: habits ?? this.habits,
      );

  @override
  List<Object?> get props => [status, habits];
}
