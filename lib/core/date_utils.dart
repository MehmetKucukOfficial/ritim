/// Takvim günü yardımcıları.
///
/// Günler `yyyy-MM-dd` anahtarlarıyla saklanır; böylece saat dilimi ve
/// yaz saati değişimleri seri hesaplarını bozmaz.
library;

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// Gün ekler/çıkarır. `Duration(days: n)` yerine takvim aritmetiği kullanır,
/// bu yüzden yaz saati geçişlerinde de doğru güne düşer.
DateTime addDays(DateTime d, int days) => DateTime(d.year, d.month, d.day + days);

String dayKey(DateTime d) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${d.year.toString().padLeft(4, '0')}-${two(d.month)}-${two(d.day)}';
}

DateTime parseDayKey(String key) => DateTime.parse(key);

const trWeekdaysShort = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];

const trWeekdaysLong = [
  'Pazartesi',
  'Salı',
  'Çarşamba',
  'Perşembe',
  'Cuma',
  'Cumartesi',
  'Pazar',
];

const trMonths = [
  'Ocak',
  'Şubat',
  'Mart',
  'Nisan',
  'Mayıs',
  'Haziran',
  'Temmuz',
  'Ağustos',
  'Eylül',
  'Ekim',
  'Kasım',
  'Aralık',
];

/// Örn. "9 Aralık, Çarşamba"
String formatLongTr(DateTime d) =>
    '${d.day} ${trMonths[d.month - 1]}, ${trWeekdaysLong[d.weekday - 1]}';

/// Örn. "9 Aralık 2026"
String formatShortTr(DateTime d) => '${d.day} ${trMonths[d.month - 1]} ${d.year}';
