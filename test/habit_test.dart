import 'package:flutter_test/flutter_test.dart';
import 'package:ritim/domain/habit.dart';

void main() {
  final habit = Habit(
    id: 'h1',
    name: 'Kitap oku',
    emoji: '📚',
    colorValue: 0xFF5B5BD6,
    createdAt: DateTime(2026, 12, 1, 8, 30),
    completedDays: const {'2026-12-02', '2026-12-01'},
  );

  test('JSON gidiş-dönüşünde veri kaybolmaz', () {
    expect(Habit.fromJson(habit.toJson()), habit);
  });

  test('toggled günü ekler ve tekrar çağrıldığında kaldırır', () {
    final day = DateTime(2026, 12, 9);
    final once = habit.toggled(day);
    expect(once.isDoneOn(day), isTrue);
    expect(once.toggled(day).isDoneOn(day), isFalse);
    expect(habit.isDoneOn(day), isFalse, reason: 'orijinal değişmemeli');
  });
}
