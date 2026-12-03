import 'package:flutter/material.dart';

/// Book palette for Abubakar Diary.
///
/// Light mode is a paper diary: cream pages, ink-brown text, deep-green
/// leather and gold accents. Dark mode is the same book at night: warm
/// dark-brown pages, parchment text, the same gold.
abstract final class BookColors {
  // Leather + gold (shared by both modes)
  static const Color leather = Color(0xFF173F2C);
  static const Color leatherDeep = Color(0xFF0C271A);
  static const Color gold = Color(0xFFC9A227);
  static const Color goldSoft = Color(0xFFB8860B);

  // Light — paper diary
  static const Color paper = Color(0xFFF6EFDB);
  static const Color paperCard = Color(0xFFFFFBEC);
  static const Color ink = Color(0xFF3E2F23);
  static const Color inkSoft = Color(0xFF7A6A58);
  static const Color lineLight = Color(0xFFD8C9A3);

  // Dark — the book at night
  static const Color nightPaper = Color(0xFF1D1712);
  static const Color nightCard = Color(0xFF2A211A);
  static const Color nightInk = Color(0xFFEFE3C8);
  static const Color nightInkSoft = Color(0xFFB8A888);
  static const Color lineDark = Color(0xFF4A3B2A);
}

/// True when [text] contains Arabic-script characters (Urdu etc.), so
/// the text must be laid out right-to-left.
bool containsUrduScript(String text) {
  for (final int rune in text.runes) {
    if ((rune >= 0x0600 && rune <= 0x06FF) ||
        (rune >= 0x0750 && rune <= 0x077F) ||
        (rune >= 0xFB50 && rune <= 0xFDFF) ||
        (rune >= 0xFE70 && rune <= 0xFEFF)) {
      return true;
    }
  }
  return false;
}

TextDirection directionForText(String text) =>
    containsUrduScript(text) ? TextDirection.rtl : TextDirection.ltr;

TextAlign alignForText(String text) =>
    containsUrduScript(text) ? TextAlign.right : TextAlign.left;

ThemeData diaryLightTheme() {
  final ColorScheme scheme = ColorScheme.fromSeed(
    seedColor: BookColors.leather,
    brightness: Brightness.light,
    primary: BookColors.leather,
    secondary: BookColors.goldSoft,
    surface: BookColors.paperCard,
    onSurface: BookColors.ink,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: BookColors.paper,
    appBarTheme: const AppBarThemeData(
      backgroundColor: BookColors.leather,
      foregroundColor: Color(0xFFF6EFDB),
      elevation: 0,
      scrolledUnderElevation: 0,
      iconTheme: IconThemeData(color: Color(0xFFF6EFDB)),
      actionsIconTheme: IconThemeData(color: Color(0xFFF6EFDB)),
      titleTextStyle: TextStyle(
        fontFamily: 'Nastaliq',
        fontSize: 20,
        color: Color(0xFFF6EFDB),
      ),
    ),
    cardTheme: CardThemeData(
      color: BookColors.paperCard,
      elevation: 1.5,
      shadowColor: const Color(0x333E2F23),
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.all(Radius.circular(14)),
        side: BorderSide(color: BookColors.gold.withValues(alpha: 0.45)),
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: BookColors.leather,
      foregroundColor: Color(0xFFF6EFDB),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: BookColors.leather,
        foregroundColor: const Color(0xFFF6EFDB),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: BookColors.leather),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: BookColors.paperCard,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: BookColors.lineLight),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: BookColors.lineLight),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: BookColors.goldSoft, width: 1.6),
      ),
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: BookColors.paperCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(18)),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: BookColors.paperCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: BookColors.leather,
      contentTextStyle: TextStyle(color: Color(0xFFF6EFDB)),
    ),
    dividerTheme: const DividerThemeData(color: BookColors.lineLight),
    chipTheme: ChipThemeData(
      backgroundColor: BookColors.paperCard,
      selectedColor: BookColors.leather,
      checkmarkColor: const Color(0xFFF6EFDB),
      labelStyle: const TextStyle(color: BookColors.ink),
      secondaryLabelStyle: const TextStyle(color: Color(0xFFF6EFDB)),
      side: const BorderSide(color: BookColors.lineLight),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
    ),
  );
}

ThemeData diaryDarkTheme() {
  final ColorScheme scheme = ColorScheme.fromSeed(
    seedColor: BookColors.leather,
    brightness: Brightness.dark,
    primary: BookColors.gold,
    secondary: BookColors.gold,
    surface: BookColors.nightCard,
    onSurface: BookColors.nightInk,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: BookColors.nightPaper,
    appBarTheme: const AppBarThemeData(
      backgroundColor: BookColors.leatherDeep,
      foregroundColor: BookColors.nightInk,
      elevation: 0,
      scrolledUnderElevation: 0,
      iconTheme: IconThemeData(color: BookColors.nightInk),
      actionsIconTheme: IconThemeData(color: BookColors.nightInk),
      titleTextStyle: TextStyle(
        fontFamily: 'Nastaliq',
        fontSize: 20,
        color: BookColors.nightInk,
      ),
    ),
    cardTheme: CardThemeData(
      color: BookColors.nightCard,
      elevation: 1.5,
      shadowColor: const Color(0x66000000),
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.all(Radius.circular(14)),
        side: BorderSide(color: BookColors.gold.withValues(alpha: 0.35)),
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: BookColors.gold,
      foregroundColor: Color(0xFF1D1712),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: BookColors.gold,
        foregroundColor: const Color(0xFF1D1712),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: BookColors.gold),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: BookColors.nightCard,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: BookColors.lineDark),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: BookColors.lineDark),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: BookColors.gold, width: 1.6),
      ),
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: BookColors.nightCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(18)),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: BookColors.nightCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: BookColors.nightCard,
      contentTextStyle: TextStyle(color: BookColors.nightInk),
    ),
    dividerTheme: const DividerThemeData(color: BookColors.lineDark),
    chipTheme: ChipThemeData(
      backgroundColor: BookColors.nightCard,
      selectedColor: BookColors.gold,
      checkmarkColor: const Color(0xFF1D1712),
      labelStyle: const TextStyle(color: BookColors.nightInk),
      secondaryLabelStyle: const TextStyle(color: Color(0xFF1D1712)),
      side: const BorderSide(color: BookColors.lineDark),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
    ),
  );
}

/// Cream-paper background with faint ruled lines and a soft red margin
/// line, like a real diary page. Used behind the entry list.
class PaperBackground extends StatelessWidget {
  final Widget child;

  const PaperBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    return CustomPaint(
      painter: _RuledLinesPainter(dark: dark),
      child: child,
    );
  }
}

class _RuledLinesPainter extends CustomPainter {
  final bool dark;

  const _RuledLinesPainter({required this.dark});

  @override
  void paint(Canvas canvas, Size size) {
    final Paint linePaint = Paint()
      ..color = (dark ? BookColors.lineDark : BookColors.lineLight)
          .withValues(alpha: dark ? 0.35 : 0.5)
      ..strokeWidth = 1;
    const double step = 32;
    for (double y = step; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
    }
    // Margin line down the left edge, like a ruled register.
    final Paint marginPaint = Paint()
      ..color = const Color(0xFFB0533C).withValues(alpha: dark ? 0.25 : 0.35)
      ..strokeWidth = 1.4;
    canvas.drawLine(
      const Offset(26, 0),
      Offset(26, size.height),
      marginPaint,
    );
  }

  @override
  bool shouldRepaint(_RuledLinesPainter oldDelegate) =>
      oldDelegate.dark != dark;
}
