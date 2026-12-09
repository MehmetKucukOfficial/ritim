import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ritim/bloc/habits_bloc.dart';
import 'package:ritim/domain/habit.dart';

import 'helpers/in_memory_habit_repository.dart';

void main() {
  final now = DateTime(2026, 12, 9, 10);
  final today = DateTime(2026, 12, 9);

  final water = Habit(
    id: 'water',
    name: 'Su iç',
    emoji: '💧',
    colorValue: 0xFF0090FF,
    createdAt: DateTime(2026, 11, 1),
  );

  late InMemoryHabitRepository repository;

  HabitsBloc build() => HabitsBloc(repository: repository, clock: () => now);

  setUp(() => repository = InMemoryHabitRepository([water]));

  blocTest<HabitsBloc, HabitsState>(
    'başlatıldığında kayıtlı alışkanlıkları yükler',
    build: build,
    act: (bloc) => bloc.add(const HabitsStarted()),
    expect: () => [
      HabitsState(status: HabitsStatus.ready, habits: [water]),
    ],
  );

  blocTest<HabitsBloc, HabitsState>(
    'depo okunamazsa failure durumuna geçer',
    build: () => HabitsBloc(repository: FailingHabitRepository()),
    act: (bloc) => bloc.add(const HabitsStarted()),
    expect: () => [const HabitsState(status: HabitsStatus.failure)],
    errors: () => [isA<StateError>()],
  );

  blocTest<HabitsBloc, HabitsState>(
    'yeni alışkanlık ekler, adı kırpar ve kaydeder',
    build: build,
    act: (bloc) => bloc
      ..add(const HabitsStarted())
      ..add(
        const HabitAdded(name: '  Kitap oku ', emoji: '📚', colorValue: 1),
      ),
    skip: 1,
    expect: () => [
      isA<HabitsState>()
          .having((s) => s.habits.length, 'adet', 2)
          .having((s) => s.habits.last.name, 'ad', 'Kitap oku')
          .having((s) => s.habits.last.createdAt, 'oluşturulma', now),
    ],
    verify: (_) => expect(repository.saved.length, 2),
  );

  blocTest<HabitsBloc, HabitsState>(
    'bugünü işaretler ve ikinci dokunuşta geri alır',
    build: build,
    act: (bloc) => bloc
      ..add(const HabitsStarted())
      ..add(const HabitToggled('water'))
      ..add(const HabitToggled('water')),
    skip: 1,
    expect: () => [
      isA<HabitsState>()
          .having((s) => s.habits.single.isDoneOn(today), 'bugün', isTrue),
      isA<HabitsState>()
          .having((s) => s.habits.single.isDoneOn(today), 'bugün', isFalse),
    ],
    verify: (_) => expect(repository.saveCount, 2),
  );

  blocTest<HabitsBloc, HabitsState>(
    'gelecekteki bir gün işaretlenemez',
    build: build,
    act: (bloc) => bloc
      ..add(const HabitsStarted())
      ..add(HabitToggled('water', day: DateTime(2026, 12, 10))),
    skip: 1,
    expect: () => <HabitsState>[],
  );

  blocTest<HabitsBloc, HabitsState>(
    'alışkanlığı düzenler',
    build: build,
    act: (bloc) => bloc
      ..add(const HabitsStarted())
      ..add(
        const HabitEdited(id: 'water', name: '3 L su', emoji: '🥤', colorValue: 2),
      ),
    skip: 1,
    expect: () => [
      HabitsState(
        status: HabitsStatus.ready,
        habits: [water.copyWith(name: '3 L su', emoji: '🥤', colorValue: 2)],
      ),
    ],
  );

  blocTest<HabitsBloc, HabitsState>(
    'alışkanlığı siler',
    build: build,
    act: (bloc) => bloc
      ..add(const HabitsStarted())
      ..add(const HabitDeleted('water')),
    skip: 1,
    expect: () => [const HabitsState(status: HabitsStatus.ready)],
    verify: (_) => expect(repository.saved, isEmpty),
  );
}
