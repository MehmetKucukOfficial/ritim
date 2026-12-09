import '../core/date_utils.dart';
import 'habit.dart';

/// Bir alışkanlığın istatistiklerini hesaplayan saf fonksiyonlar.
abstract final class HabitStats {
  /// Bugünden geriye doğru kesintisiz tamamlanan gün sayısı.
  ///
  /// Bugün henüz işaretlenmediyse seri bozulmuş sayılmaz; dünden itibaren
  /// sayılır. Böylece kullanıcı sabah uygulamayı açtığında serisini "0"
  /// olarak görmez.
  static int currentStreak(Habit habit, DateTime today) {
    var day = dateOnly(today);
    if (!habit.isDoneOn(day)) day = addDays(day, -1);
    var count = 0;
    while (habit.isDoneOn(day)) {
      count++;
      day = addDays(day, -1);
    }
    return count;
  }

  /// Tüm geçmişteki en uzun kesintisiz seri.
  static int longestStreak(Habit habit) {
    final days = habit.completedDays.map(parseDayKey).toList()..sort();
    var best = 0;
    var run = 0;
    DateTime? previous;
    for (final day in days) {
      run = previous != null && addDays(previous, 1) == day ? run + 1 : 1;
      if (run > best) best = run;
      previous = day;
    }
    return best;
  }

  /// Son [window] gündeki tamamlanma oranı (0–1). Alışkanlık daha yeni
  /// oluşturulduysa yalnızca oluşturulduğu günden bu yana sayılır.
  static double completionRate(Habit habit, DateTime today, {int window = 30}) {
    final end = dateOnly(today);
    var start = addDays(end, -(window - 1));
    final created = dateOnly(habit.createdAt);
    if (created.isAfter(start)) start = created;

    var total = 0;
    var done = 0;
    for (var day = start; !day.isAfter(end); day = addDays(day, 1)) {
      total++;
      if (habit.isDoneOn(day)) done++;
    }
    return total == 0 ? 0 : done / total;
  }
}
