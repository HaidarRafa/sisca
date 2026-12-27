import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Latar doodle adaptif untuk layar autentikasi (Login & Register).
///
/// Mengikuti tema sistem (`Theme.of(context).brightness`):
/// - Light mode: latar teal sangat muda (`#EEF7F5`), doodle teal 10%, input
///   putih, teks gelap, ikon status bar gelap.
/// - Dark mode: latar hijau sangat gelap (`#0A1412`), doodle putih 6%, input
///   gelap dengan teks terang, ikon status bar terang.
class AuthDoodleBackground extends StatelessWidget {
  const AuthDoodleBackground({super.key, required this.builder});

  /// Dibangun di dalam [Theme] penyesuaian latar input agar `Theme.of(context)`
  /// tetap mengikuti tema sistem.
  final WidgetBuilder builder;

  static const Color lightBackgroundColor = Color(0xFFEEF7F5);
  static const Color lightDoodleColor = Color(0xFF00695C);
  static const double lightDoodleOpacity = 0.04;

  static const Color darkBackgroundColor = Color(0xFF0A1412);
  static const Color darkInputFillColor = Color(0xFF152421);
  static const Color darkDoodleColor = Colors.white;
  static const double darkDoodleOpacity = 0.025;

  static final SystemUiOverlayStyle _lightOverlayStyle =
      SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: lightBackgroundColor,
        systemNavigationBarIconBrightness: Brightness.dark,
      );

  static final SystemUiOverlayStyle _darkOverlayStyle =
      SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: darkBackgroundColor,
        systemNavigationBarIconBrightness: Brightness.light,
      );

  ThemeData _buildAuthTheme(ThemeData base, {required bool isDark}) {
    final ColorScheme colorScheme = base.colorScheme;
    final Color background = isDark
        ? darkBackgroundColor
        : lightBackgroundColor;
    final Color fill = isDark ? darkInputFillColor : Colors.white;
    const BorderRadius radius12 = BorderRadius.all(Radius.circular(12));

    return base.copyWith(
      scaffoldBackgroundColor: background,
      inputDecorationTheme: base.inputDecorationTheme.copyWith(
        filled: true,
        fillColor: WidgetStateColor.resolveWith((Set<WidgetState> states) {
          if (states.contains(WidgetState.disabled)) {
            return fill.withValues(alpha: 0.65);
          }
          return fill;
        }),
        enabledBorder: OutlineInputBorder(
          borderRadius: radius12,
          borderSide: BorderSide(
            color: colorScheme.outlineVariant.withValues(alpha: 0.55),
          ),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: radius12,
          borderSide: BorderSide(
            color: colorScheme.outlineVariant.withValues(alpha: 0.35),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData currentTheme = Theme.of(context);
    final bool isDark = currentTheme.brightness == Brightness.dark;
    final Color background = isDark
        ? darkBackgroundColor
        : lightBackgroundColor;
    final Color doodleTint = isDark
        ? darkDoodleColor.withValues(alpha: darkDoodleOpacity)
        : lightDoodleColor.withValues(alpha: lightDoodleOpacity);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? _darkOverlayStyle : _lightOverlayStyle,
      child: Theme(
        data: _buildAuthTheme(currentTheme, isDark: isDark),
        child: ColoredBox(
          color: background,
          child: Stack(
            children: <Widget>[
              Positioned.fill(
                child: IgnorePointer(
                  child: ExcludeSemantics(
                    child: RepaintBoundary(
                      child: ClipRect(
                        child: CustomPaint(
                          painter: _AuthDoodlePainter(color: doodleTint),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Builder(builder: builder),
            ],
          ),
        ),
      ),
    );
  }
}

class _AuthDoodlePainter extends CustomPainter {
  const _AuthDoodlePainter({required this.color});

  final Color color;

  static const List<IconData> _icons = <IconData>[
    Icons.inventory_2_outlined,
    Icons.calendar_today_outlined,
    Icons.check_circle_outline,
    Icons.meeting_room_outlined,
    Icons.assignment_outlined,
    Icons.key_outlined,
    Icons.laptop_outlined,
    Icons.schedule_outlined,
    Icons.chair_outlined,
    Icons.camera_alt_outlined,
    Icons.qr_code_2_outlined,
    Icons.build_outlined,
  ];

  static const List<double> _angles = <double>[
    -0.22,
    0.18,
    -0.10,
    0.24,
    0.08,
    -0.26,
  ];

  static const List<double> _sizes = <double>[26, 24, 28, 24, 26, 28];

  static const double _cellWidth = 88;
  static const double _cellHeight = 88;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) {
      return;
    }

    final int rows = (size.height / _cellHeight).ceil() + 1;
    final int cols = (size.width / _cellWidth).ceil() + 2;

    for (int row = 0; row < rows; row++) {
      final double rowOffsetX = row.isOdd ? _cellWidth / 2 : 0;
      for (int col = -1; col < cols; col++) {
        final int index = (row * 5 + col.abs() * 3 + (row.isOdd ? 7 : 0)).abs();
        final IconData icon = _icons[index % _icons.length];
        final double angle = _angles[index % _angles.length];
        final double iconSize = _sizes[index % _sizes.length];

        final double centerX = col * _cellWidth + rowOffsetX + _cellWidth / 2;
        final double centerY = row * _cellHeight + _cellHeight / 2;

        final TextPainter painter = TextPainter(
          textDirection: TextDirection.ltr,
          text: TextSpan(
            text: String.fromCharCode(icon.codePoint),
            style: TextStyle(
              fontSize: iconSize,
              fontFamily: icon.fontFamily,
              package: icon.fontPackage,
              color: color,
            ),
          ),
        )..layout();

        canvas.save();
        canvas.translate(centerX, centerY);
        canvas.rotate(angle);
        painter.paint(canvas, Offset(-painter.width / 2, -painter.height / 2));
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(covariant _AuthDoodlePainter oldDelegate) =>
      oldDelegate.color != color;
}
