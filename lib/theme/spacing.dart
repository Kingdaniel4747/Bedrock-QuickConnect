/// Abstände in einem 4er-Raster.
abstract final class Space {
  static const double xs = 4;
  static const double s = 8;
  static const double m = 12;
  static const double l = 16;
  static const double xl = 24;
  static const double xxl = 32;

  /// Seitenrand links und rechts.
  static const double page = 18;

  /// Maximale Inhaltsbreite auf Tablets.
  static const double maxWidth = 640;
}

/// Kantige, nur leicht gebrochene Ecken.
abstract final class Radii {
  static const double block = 4;
  static const double card = 6;
  static const double dialog = 8;
}

/// Kantenhöhen der Blockknöpfe.
abstract final class Bevel {
  static const double edge = 4;
  static const double pressed = 1;
  static const double light = 2;
}
