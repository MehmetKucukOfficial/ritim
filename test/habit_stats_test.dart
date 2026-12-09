import 'package:flutter_test/flutter_test.dart';
import 'package:ritim/core/date_utils.dart';
import 'package:ritim/domain/habit.dart';
import 'package:ritim/domain/habit_stats.dart';

void main() {
  final today = DateTime(2026, 12, 9);

  Habit habitWith(Iterable<DateTime> days, {DateTime? createdAt}) => Habit(
        id: 'h1',
        name: 'Su iç',
        emoji: '💧',
        colorValue: 0xFF0090FF,
        createdAt: createdAt ?? DateTime(2026, 1, 1),
        completedDays: days.map(dayKey).toSet(),
      );

  DateTime ago(int n) => addDays(today, -n);

  group('currentStreak', () {
    test('bugünle biten ardışık günleri sayar', () {
      final habit = habitWith([ago(0), ago(1), ago(2), ago(4)]);
      expect(HabitStats.currentStreak(habit, today), 3);
    });

    test('bugün henüz yapılmadıysa seri bozulmaz', () {
      final habit = habitWith([ago(1), ago(2)]);
      expect(HabitStats.currentStreak(habit, today), 2);
    });

    test('dünden önce boşluk varsa seri sıfırdır', () {
      final habit = habitWith([ago(2), ago(3)]);
      expect(HabitStats.currentStreak(habit, today), 0);
    });
  });

  group('longestStreak', () {
    test('ay sınırını aşan seriyi doğru hesaplar', () {
      final habit = habitWith([
        DateTime(2026, 11, 29),
        DateTime(2026, 11, 30),
        DateTime(2026, 12, 1),
        DateTime(2026, 12, 5),
      ]);
      expect(HabitStats.longestStreak(habit), 3);
    });

    test('yaz saati geçişinde (29 Mart) seri kopmaz', () {
      final habit = habitWith([
        DateTime(2026, 3, 28),
        DateTime(2026, 3, 29),
        DateTime(2026, 3, 30),
      ]);
      expect(HabitStats.longestStreak(habit), 3);
    });

    test('hiç kayıt yoksa 0 döner', () {
      expect(HabitStats.longestStreak(habitWith([])), 0);
    });
  });

  group('completionRate', () {
    test('yalnızca oluşturulduğu günden itibaren sayar', () {
      final habit = habitWith(
        [ago(0), ago(2), ago(4), ago(6), ago(8)],
        createdAt: ago(9),
      );
      expect(HabitStats.completionRate(habit, today), closeTo(0.5, 1e-9));
    });

    test('30 günlük pencereyi aşan eski kayıtları saymaz', () {
      final habit = habitWith([for (var i = 0; i < 60; i++) ago(i)]);
      expect(HabitStats.completionRate(habit, today), 1);
    });
  });

  test('dayKey ay ve günü sıfırla doldurur', () {
    expect(dayKey(DateTime(2026, 3, 7)), '2026-03-07');
  });
}
