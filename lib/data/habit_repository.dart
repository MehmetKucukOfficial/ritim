import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/habit.dart';

/// Alışkanlıkların kalıcı olarak saklandığı yer. Arayüz sayesinde Bloc
/// depolama detaylarını bilmez; testlerde bellek içi bir sahte ile değiştirilir.
abstract interface class HabitRepository {
  Future<List<Habit>> load();
  Future<void> save(List<Habit> habits);
}

class SharedPrefsHabitRepository implements HabitRepository {
  SharedPrefsHabitRepository(this._prefs);

  static const storageKey = 'ritim.habits.v1';

  final SharedPreferences _prefs;

  @override
  Future<List<Habit>> load() async {
    final raw = _prefs.getString(storageKey);
    if (raw == null) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => Habit.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> save(List<Habit> habits) async {
    final raw = jsonEncode(habits.map((h) => h.toJson()).toList());
    await _prefs.setString(storageKey, raw);
  }
}
