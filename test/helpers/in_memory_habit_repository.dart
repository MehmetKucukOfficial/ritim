import 'package:ritim/data/habit_repository.dart';
import 'package:ritim/domain/habit.dart';

class InMemoryHabitRepository implements HabitRepository {
  InMemoryHabitRepository([List<Habit> initial = const []])
      : _habits = List.of(initial);

  List<Habit> _habits;
  int saveCount = 0;

  List<Habit> get saved => List.unmodifiable(_habits);

  @override
  Future<List<Habit>> load() async => List.of(_habits);

  @override
  Future<void> save(List<Habit> habits) async {
    _habits = List.of(habits);
    saveCount++;
  }
}

class FailingHabitRepository implements HabitRepository {
  @override
  Future<List<Habit>> load() => Future.error(StateError('disk okunamadı'));

  @override
  Future<void> save(List<Habit> habits) async {}
}
