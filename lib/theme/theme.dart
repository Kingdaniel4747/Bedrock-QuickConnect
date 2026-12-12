import 'package:flutter/material.dart';

import 'colors.dart';
import 'spacing.dart';
import 'typography.dart';

ThemeData buildTheme(AppColors c) {
  final scheme = ColorScheme(
    brightness: c.brightness,
    primary: c.grass,
    onPrimary: c.onGrass,
    primaryContainer: c.grassEdge,
    onPrimaryContainer: c.text,
    secondary: c.gold,
    onSecondary: c.onGrass,
    error: c.redstone,
    onError: c.onRedstone,
    surface: c.surface,
    onSurface: c.text,
    onSurfaceVariant: c.muted,
    surfaceContainerLowest: c.ground,
    surfaceContainerLow: c.surface,
    surfaceContainer: c.surface,
    surfaceContainerHigh: c.raised,
    surfaceContainerHighest: c.raised,
    outline: c.line,
    outlineVariant: c.line,
  );
  final text = AppType.textTheme(c.text, c.muted);
  const blockShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(Radii.block)),
  );
  final fieldBorder = OutlineInputBorder(
    borderRadius: const BorderRadius.all(Radius.circular(Radii.block)),
    borderSide: BorderSide(color: c.line),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: c.brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: c.ground,
    canvasColor: c.ground,
    textTheme: text,
    extensions: [c],
    splashFactory: InkSparkle.splashFactory,
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: c.grass,
      selectionColor: c.grass.withValues(alpha: .35),
      selectionHandleColor: c.grass,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: c.ground,
      surfaceTintColor: Colors.transparent,
      foregroundColor: c.text,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: AppType.pixel(20, weight: FontWeight.w700, color: c.text),
    ),
    iconTheme: IconThemeData(color: c.text),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        foregroundColor: c.text,
        shape: blockShape,
        minimumSize: const Size.square(44),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: c.grass,
        foregroundColor: c.onGrass,
        disabledBackgroundColor: c.raised,
        disabledForegroundColor: c.muted,
        shape: blockShape,
        textStyle: text.labelLarge,
        minimumSize: const Size(64, 44),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: c.text,
        shape: blockShape,
        textStyle: text.labelLarge,
        minimumSize: const Size(64, 44),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: c.text,
        side: BorderSide(color: c.line, width: 1.5),
        shape: blockShape,
        textStyle: text.labelLarge,
        minimumSize: const Size(64, 44),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.raised,
      border: fieldBorder,
      enabledBorder: fieldBorder,
      focusedBorder: fieldBorder.copyWith(
        borderSide: BorderSide(color: c.grass, width: 2),
      ),
      errorBorder: fieldBorder.copyWith(
        borderSide: BorderSide(color: c.redstone),
      ),
      labelStyle: TextStyle(color: c.muted),
      floatingLabelStyle: TextStyle(color: c.grass),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: Space.m,
        vertical: Space.m,
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? c.onGrass : c.muted,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? c.grass : c.raised,
      ),
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? c.grass : c.line,
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.all(Radius.circular(Radii.dialog)),
        side: BorderSide(color: c.line),
      ),
      titleTextStyle: AppType.pixel(20, weight: FontWeight.w700, color: c.text),
      contentTextStyle: text.bodyMedium?.copyWith(color: c.text),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      dragHandleColor: c.line,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(Radii.dialog)),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: c.raised,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.all(Radius.circular(Radii.block)),
        side: BorderSide(color: c.line),
      ),
      textStyle: text.bodyMedium?.copyWith(color: c.text),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: c.text,
      contentTextStyle: TextStyle(color: c.ground),
      shape: blockShape,
    ),
    listTileTheme: ListTileThemeData(
      iconColor: c.muted,
      textColor: c.text,
      subtitleTextStyle: text.bodyMedium?.copyWith(color: c.muted),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      height: 68,
      indicatorColor: c.grass.withValues(alpha: .2),
      indicatorShape: blockShape,
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(
          color: s.contains(WidgetState.selected) ? c.grass : c.muted,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => AppType.pixel(
          13,
          color: s.contains(WidgetState.selected) ? c.text : c.muted,
        ),
      ),
    ),
    dividerTheme: DividerThemeData(color: c.line, space: 1, thickness: 1),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: c.grass),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: c.text,
        borderRadius: const BorderRadius.all(Radius.circular(Radii.block)),
      ),
      textStyle: TextStyle(color: c.ground, fontSize: 13),
    ),
  );
}
