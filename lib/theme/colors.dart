import 'package:flutter/material.dart';

/// Farbwelt der App: ruhige Schiefer-Töne, Gras als einziger Akzent.
/// Erde, Gold und Redstone erscheinen nur dort, wo sie etwas bedeuten.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.brightness,
    required this.ground,
    required this.surface,
    required this.raised,
    required this.line,
    required this.text,
    required this.muted,
    required this.grass,
    required this.grassEdge,
    required this.grassLight,
    required this.onGrass,
    required this.dirt,
    required this.dirtDark,
    required this.gold,
    required this.redstone,
    required this.redstoneEdge,
    required this.onRedstone,
  });

  final Brightness brightness;

  /// Hintergrund der Seite.
  final Color ground;

  /// Karten, Leisten, Dialoge.
  final Color surface;

  /// Erhöhte Flächen in Karten: Symbolkacheln, Eingabefelder.
  final Color raised;

  /// Feine Umrandungen.
  final Color line;
  final Color text;
  final Color muted;

  /// Akzent: Grasblock (Fläche, dunkle Unterkante, helle Oberkante).
  final Color grass;
  final Color grassEdge;
  final Color grassLight;
  final Color onGrass;

  /// Erde unter dem Gras, nur in Pixelgrafiken.
  final Color dirt;
  final Color dirtDark;

  /// Warten / Übergänge.
  final Color gold;

  /// Fehler und Stopp.
  final Color redstone;
  final Color redstoneEdge;
  final Color onRedstone;

  static const dark = AppColors(
    brightness: Brightness.dark,
    ground: Color(0xff111411),
    surface: Color(0xff1a1f1a),
    raised: Color(0xff242b24),
    line: Color(0xff313a30),
    text: Color(0xffecf1e8),
    muted: Color(0xffa3ad9e),
    grass: Color(0xff6dbe45),
    grassEdge: Color(0xff3d7526),
    grassLight: Color(0xff98dc6c),
    onGrass: Color(0xff0d1a07),
    dirt: Color(0xff7a5232),
    dirtDark: Color(0xff57391f),
    gold: Color(0xffe8b93a),
    redstone: Color(0xffe0474c),
    redstoneEdge: Color(0xff8f2226),
    onRedstone: Color(0xff1e0506),
  );

  static const light = AppColors(
    brightness: Brightness.light,
    ground: Color(0xffedf0ea),
    surface: Color(0xffffffff),
    raised: Color(0xfff2f5ef),
    line: Color(0xffd3dacf),
    text: Color(0xff1a1f18),
    muted: Color(0xff566050),
    grass: Color(0xff58a835),
    grassEdge: Color(0xff336b1d),
    grassLight: Color(0xff7fc757),
    onGrass: Color(0xff0b1706),
    dirt: Color(0xff8a5d3a),
    dirtDark: Color(0xff633f24),
    gold: Color(0xffa87a00),
    redstone: Color(0xffd23b40),
    redstoneEdge: Color(0xff86191d),
    onRedstone: Color(0xffffffff),
  );

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(covariant AppColors? other, double t) =>
      other == null || t < .5 ? this : other;
}

extension AppColorsContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
}
