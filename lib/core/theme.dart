import 'package:flutter/material.dart';

abstract final class RitimTheme {
  static const seed = Color(0xFF5B5BD6);

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(seedColor: seed, brightness: brightness);
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

/// Alışkanlıklar için seçilebilir renkler (ARGB).
const habitColorValues = <int>[
  0xFF5B5BD6, // indigo
  0xFF0E9F6E, // yeşil
  0xFFE5484D, // kırmızı
  0xFFF76B15, // turuncu
  0xFF0090FF, // mavi
  0xFFD6409F, // pembe
  0xFF8E4EC6, // mor
  0xFF12A594, // turkuaz
];

const habitEmojis = <String>[
  '💧', '📚', '🏃', '🧘', '💪', '🥗',
  '😴', '✍️', '🎸', '🧠', '🚭', '🌱',
];

/// Verilen arka plan rengi üzerinde okunaklı yazı rengi.
Color onColor(Color background) =>
    ThemeData.estimateBrightnessForColor(background) == Brightness.dark
        ? Colors.white
        : Colors.black87;
