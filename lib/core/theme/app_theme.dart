import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Tema Material 3 aplikasi. Dark mode mengikuti setelan sistem (PRD §11).
class AppTheme {
  const AppTheme._();

  static const BorderRadius _radius12 = BorderRadius.all(Radius.circular(12));
  static const BorderRadius _radius16 = BorderRadius.all(Radius.circular(16));

  static ThemeData get light => _build(Brightness.light);

  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final bool isLight = brightness == Brightness.light;
    final ColorScheme baseScheme = ColorScheme.fromSeed(
      seedColor: AppColors.seed,
      brightness: brightness,
    );

    final ColorScheme colorScheme = isLight
        ? baseScheme.copyWith(
            surface: const Color(0xFFFAFDFC),
            onSurface: const Color(0xFF141D1B),
            onSurfaceVariant: const Color(0xFF3F4947),
            surfaceContainerLowest: const Color(0xFFFFFFFF),
            surfaceContainerLow: const Color(0xFFF3F7F6),
            surfaceContainer: const Color(0xFFEDF3F2),
            surfaceContainerHigh: const Color(0xFFE7EEED),
            surfaceContainerHighest: const Color(0xFFE1E9E7),
            outlineVariant: const Color(0xFFCFD9D7),
          )
        : baseScheme.copyWith(
            surface: const Color(0xFF0E1413),
            onSurface: const Color(0xFFE3EAE8),
            onSurfaceVariant: const Color(0xFFBAC6C3),
            surfaceContainerLowest: const Color(0xFF0A0F0E),
            surfaceContainerLow: const Color(0xFF141C1B),
            surfaceContainer: const Color(0xFF1A2322),
            surfaceContainerHigh: const Color(0xFF212B29),
            surfaceContainerHighest: const Color(0xFF293432),
            outlineVariant: const Color(0xFF384543),
          );

    final TextTheme baseTextTheme = ThemeData(
      brightness: brightness,
      colorScheme: colorScheme,
    ).textTheme;

    final TextTheme textTheme = baseTextTheme
        .copyWith(
          headlineMedium: baseTextTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
          ),
          headlineSmall: baseTextTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
          ),
          titleLarge: baseTextTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
          titleMedium: baseTextTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
          labelLarge: baseTextTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        )
        .apply(
          bodyColor: colorScheme.onSurface,
          displayColor: colorScheme.onSurface,
        );

    final Color inputFill = isLight
        ? colorScheme.surfaceContainerLow
        : colorScheme.surfaceContainerHigh;
    final Color inputDisabledFill = colorScheme.onSurface.withValues(
      alpha: isLight ? 0.05 : 0.06,
    );

    return ThemeData(
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      textTheme: textTheme,
      visualDensity: VisualDensity.adaptivePlatformDensity,
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: WidgetStateColor.resolveWith((Set<WidgetState> states) {
          if (states.contains(WidgetState.disabled)) {
            return inputDisabledFill;
          }
          return inputFill;
        }),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: _radius12,
          borderSide: BorderSide(
            color: isLight ? Colors.transparent : colorScheme.outlineVariant,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: _radius12,
          borderSide: BorderSide(
            color: isLight ? Colors.transparent : colorScheme.outlineVariant,
          ),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: _radius12,
          borderSide: BorderSide(
            color: isLight
                ? Colors.transparent
                : colorScheme.outlineVariant.withValues(alpha: 0.5),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: _radius12,
          borderSide: BorderSide(color: colorScheme.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: _radius12,
          borderSide: BorderSide(color: colorScheme.error, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: _radius12,
          borderSide: BorderSide(color: colorScheme.error, width: 2),
        ),
        labelStyle: TextStyle(color: colorScheme.onSurfaceVariant),
        floatingLabelStyle: WidgetStateTextStyle.resolveWith((
          Set<WidgetState> states,
        ) {
          if (states.contains(WidgetState.error)) {
            return TextStyle(
              color: colorScheme.error,
              fontWeight: FontWeight.w600,
            );
          }
          if (states.contains(WidgetState.focused)) {
            return TextStyle(
              color: colorScheme.primary,
              fontWeight: FontWeight.w600,
            );
          }
          if (states.contains(WidgetState.disabled)) {
            return TextStyle(
              color: colorScheme.onSurface.withValues(alpha: 0.38),
            );
          }
          return TextStyle(color: colorScheme.onSurfaceVariant);
        }),
        helperStyle: TextStyle(color: colorScheme.onSurfaceVariant),
        errorStyle: TextStyle(color: colorScheme.error),
        errorMaxLines: 2,
        prefixIconColor: WidgetStateColor.resolveWith((
          Set<WidgetState> states,
        ) {
          if (states.contains(WidgetState.disabled)) {
            return colorScheme.onSurface.withValues(alpha: 0.38);
          }
          if (states.contains(WidgetState.error)) {
            return colorScheme.error;
          }
          if (states.contains(WidgetState.focused)) {
            return colorScheme.primary;
          }
          return colorScheme.onSurfaceVariant;
        }),
        suffixIconColor: WidgetStateColor.resolveWith((
          Set<WidgetState> states,
        ) {
          if (states.contains(WidgetState.disabled)) {
            return colorScheme.onSurface.withValues(alpha: 0.38);
          }
          return colorScheme.onSurfaceVariant;
        }),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 52),
          padding: const EdgeInsets.symmetric(horizontal: 24),
          shape: const RoundedRectangleBorder(borderRadius: _radius12),
          textStyle: textTheme.labelLarge?.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 48),
          padding: const EdgeInsets.symmetric(horizontal: 24),
          shape: const RoundedRectangleBorder(borderRadius: _radius12),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(64, 48),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          shape: const RoundedRectangleBorder(borderRadius: _radius12),
        ),
      ),
      cardTheme: CardThemeData(
        color: isLight
            ? colorScheme.surfaceContainerLowest
            : colorScheme.surfaceContainer,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: _radius12,
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: isLight
            ? colorScheme.surfaceContainerLowest
            : colorScheme.surfaceContainerHigh,
        shape: const RoundedRectangleBorder(borderRadius: _radius16),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: _radius12),
      ),
    );
  }
}
