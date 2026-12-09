import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ritim/app.dart';
import 'package:ritim/domain/habit.dart';
import 'package:ritim/ui/home/completion_button.dart';

import 'helpers/in_memory_habit_repository.dart';

void main() {
  final now = DateTime(2026, 12, 9, 9);

  testWidgets('boş durumdan alışkanlık ekleyip bugünü tamamlar',
      (tester) async {
    final repository = InMemoryHabitRepository();
    await tester.pumpWidget(RitimApp(repository: repository, clock: () => now));
    await tester.pumpAndSettle();

    expect(find.text('Henüz alışkanlık yok'), findsOneWidget);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    // Ad girmeden kaydetmek doğrulama hatası verir.
    await tester.tap(find.text('Kaydet'));
    await tester.pump();
    expect(find.text('Alışkanlığa bir ad ver'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), 'Kitap oku');
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();

    expect(find.text('Kitap oku'), findsOneWidget);
    expect(find.text('0 / 1 tamamlandı'), findsOneWidget);

    await tester.tap(find.byType(CompletionButton));
    await tester.pumpAndSettle();

    expect(find.text('1 / 1 tamamlandı'), findsOneWidget);
    expect(find.text('🔥 1 gün seri'), findsOneWidget);
    expect(repository.saved.single.isDoneOn(now), isTrue);
  });

  testWidgets('detay sayfasında istatistikleri gösterir ve silme onayı ister',
      (tester) async {
    final repository = InMemoryHabitRepository([
      Habit(
        id: 'run',
        name: 'Koşu',
        emoji: '🏃',
        colorValue: 0xFF0E9F6E,
        createdAt: DateTime(2026, 11, 1),
        completedDays: const {'2026-12-07', '2026-12-08', '2026-12-09'},
      ),
    ]);
    await tester.pumpWidget(RitimApp(repository: repository, clock: () => now));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Koşu'));
    await tester.pumpAndSettle();

    expect(find.text('Güncel seri'), findsOneWidget);
    expect(find.text('3 gün'), findsNWidgets(2)); // güncel ve en uzun seri

    await tester.tap(find.byTooltip('Sil'));
    await tester.pumpAndSettle();
    expect(find.text('Silinsin mi?'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Sil'));
    await tester.pumpAndSettle();

    expect(find.text('Henüz alışkanlık yok'), findsOneWidget);
    expect(repository.saved, isEmpty);
  });
}
