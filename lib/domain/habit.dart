import 'package:equatable/equatable.dart';

import '../core/date_utils.dart';

/// Takip edilen tek bir alışkanlık. Değiştirilemez (immutable) bir modeldir;
/// her değişiklik yeni bir örnek üretir.
class Habit extends Equatable {
  const Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.colorValue,
    required this.createdAt,
    this.completedDays = const {},
  });

  factory Habit.fromJson(Map<String, dynamic> json) => Habit(
        id: json['id'] as String,
        name: json['name'] as String,
        emoji: json['emoji'] as String,
        colorValue: json['color'] as int,
        createdAt: DateTime.parse(json['createdAt'] as String),
        completedDays:
            (json['completedDays'] as List<dynamic>? ?? const <dynamic>[])
                .cast<String>()
                .toSet(),
      );

  final String id;
  final String name;
  final String emoji;
  final int colorValue;
  final DateTime createdAt;

  /// Tamamlanan günler, `yyyy-MM-dd` biçiminde.
  final Set<String> completedDays;

  bool isDoneOn(DateTime day) => completedDays.contains(dayKey(day));

  /// Verilen günün tamamlanma durumunu tersine çevirir.
  Habit toggled(DateTime day) {
    final key = dayKey(day);
    final next = Set<String>.of(completedDays);
    if (!next.remove(key)) next.add(key);
    return copyWith(completedDays: next);
  }

  Habit copyWith({
    String? name,
    String? emoji,
    int? colorValue,
    Set<String>? completedDays,
  }) =>
      Habit(
        id: id,
        name: name ?? this.name,
        emoji: emoji ?? this.emoji,
        colorValue: colorValue ?? this.colorValue,
        createdAt: createdAt,
        completedDays: completedDays ?? this.completedDays,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'emoji': emoji,
        'color': colorValue,
        'createdAt': createdAt.toIso8601String(),
        'completedDays': completedDays.toList()..sort(),
      };

  @override
  List<Object?> get props =>
      [id, name, emoji, colorValue, createdAt, completedDays];
}
