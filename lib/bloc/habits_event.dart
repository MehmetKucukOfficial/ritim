import 'package:equatable/equatable.dart';

sealed class HabitsEvent extends Equatable {
  const HabitsEvent();

  @override
  List<Object?> get props => const [];
}

/// Kayıtlı alışkanlıkları yükler.
final class HabitsStarted extends HabitsEvent {
  const HabitsStarted();
}

final class HabitAdded extends HabitsEvent {
  const HabitAdded({
    required this.name,
    required this.emoji,
    required this.colorValue,
  });

  final String name;
  final String emoji;
  final int colorValue;

  @override
  List<Object?> get props => [name, emoji, colorValue];
}

final class HabitEdited extends HabitsEvent {
  const HabitEdited({
    required this.id,
    required this.name,
    required this.emoji,
    required this.colorValue,
  });

  final String id;
  final String name;
  final String emoji;
  final int colorValue;

  @override
  List<Object?> get props => [id, name, emoji, colorValue];
}

final class HabitDeleted extends HabitsEvent {
  const HabitDeleted(this.id);

  final String id;

  @override
  List<Object?> get props => [id];
}

/// Bir günün tamamlanma durumunu değiştirir. [day] verilmezse bugün kullanılır.
final class HabitToggled extends HabitsEvent {
  const HabitToggled(this.id, {this.day});

  final String id;
  final DateTime? day;

  @override
  List<Object?> get props => [id, day];
}
