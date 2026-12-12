import 'package:flutter/material.dart';

/// Pixelschrift nur für Titel, Knöpfe und kurze Beschriftungen.
/// Fließtext bleibt in der Systemschrift, damit alles lesbar bleibt.
abstract final class AppType {
  static const pixelFamily = 'PixelifySans';

  static TextStyle pixel(
    double size, {
    FontWeight weight = FontWeight.w600,
    Color? color,
    double letterSpacing = .4,
    double height = 1.1,
  }) => TextStyle(
    fontFamily: pixelFamily,
    fontSize: size,
    fontWeight: weight,
    fontVariations: [FontVariation('wght', weight.value.toDouble())],
    color: color,
    letterSpacing: letterSpacing,
    height: height,
  );

  /// Adressen, Ports und Log-Zeilen: Ziffern gleich breit.
  static const data = TextStyle(
    fontFeatures: [FontFeature.tabularFigures()],
    letterSpacing: .2,
  );

  static TextTheme textTheme(Color text, Color muted) {
    final base = Typography.material2021().englishLike;
    return base
        .copyWith(
          headlineLarge: pixel(32, weight: FontWeight.w700, height: 1),
          headlineSmall: pixel(22, weight: FontWeight.w700),
          titleLarge: pixel(20, weight: FontWeight.w700),
          titleMedium: base.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          titleSmall: pixel(14, weight: FontWeight.w700, letterSpacing: 1.2),
          labelLarge: pixel(15, weight: FontWeight.w600, letterSpacing: .8),
          labelMedium: pixel(12, weight: FontWeight.w600, letterSpacing: .6),
          bodyLarge: base.bodyLarge?.copyWith(height: 1.45),
          bodyMedium: base.bodyMedium?.copyWith(height: 1.45),
        )
        .apply(bodyColor: text, displayColor: text);
  }
}
