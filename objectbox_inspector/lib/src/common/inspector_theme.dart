import 'package:flutter/material.dart';

/// The colors of the inspector.
///
/// They do not depend on the theme of the app, so that values stay readable in
/// every app. Only its brightness is followed.
class InspectorColors {
  final Color background;
  final Color text;
  final Color muted;
  final Color line;
  final Color fieldBorder;
  final Color field;

  /// Behind entities that are open or that a relation refers to.
  final Color tint;
  final Color searchMatch;
  final Color accent;
  final Color onAccent;
  final Color error;

  final Color string;
  final Color number;
  final Color date;
  final Color flex;

  const InspectorColors._({
    required this.background,
    required this.text,
    required this.muted,
    required this.line,
    required this.fieldBorder,
    required this.field,
    required this.tint,
    required this.searchMatch,
    required this.accent,
    required this.onAccent,
    required this.error,
    required this.string,
    required this.number,
    required this.date,
    required this.flex,
  });

  static const light = InspectorColors._(
    background: Color(0xFFFFFFFF),
    text: Color(0xFF14191B),
    muted: Color(0xFF59656B),
    line: Color(0xFFE4E8EA),
    fieldBorder: Color(0xFFB9C3C7),
    field: Color(0xFFF2F5F5),
    tint: Color(0xFFE6F3F1),
    searchMatch: Color(0xFFFFE58A),
    accent: Color(0xFF0A6B63),
    onAccent: Color(0xFFFFFFFF),
    error: Color(0xFFB3261E),
    string: Color(0xFF1B6A36),
    number: Color(0xFF1C4DB5),
    date: Color(0xFF86297F),
    flex: Color(0xFF844700),
  );

  static const dark = InspectorColors._(
    background: Color(0xFF101415),
    text: Color(0xFFE7ECED),
    muted: Color(0xFF9AA7AB),
    line: Color(0xFF252D30),
    fieldBorder: Color(0xFF4A575C),
    field: Color(0xFF1B2224),
    tint: Color(0xFF15302D),
    searchMatch: Color(0xFF5D5010),
    accent: Color(0xFF62D5C7),
    onAccent: Color(0xFF04211D),
    error: Color(0xFFFFB0A6),
    string: Color(0xFF86D99B),
    number: Color(0xFF93B8FF),
    date: Color(0xFFE3A3E0),
    flex: Color(0xFFE9B872),
  );

  static InspectorColors of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;
}

/// Gives the pages of the inspector their own look.
class InspectorTheme extends StatelessWidget {
  final Widget child;

  const InspectorTheme({super.key, required this.child});

  /// Values are shown in a fixed-width font. Which one exists depends on the
  /// platform.
  static const mono = TextStyle(
    fontFamily: 'Menlo',
    fontFamilyFallback: ['monospace', 'Consolas', 'Courier New'],
    fontSize: 13,
    height: 1.4,
  );

  static final fieldText = mono.copyWith(fontSize: 16);

  /// The height of rows with a single line of text.
  static double rowHeight(BuildContext context) {
    final height = MediaQuery.textScalerOf(context).scale(20) + 16;
    return height < 44 ? 44 : height;
  }

  static ThemeData _themeOf(BuildContext context) {
    final app = Theme.of(context);
    final colors = InspectorColors.of(context);

    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: color, width: width),
        );
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(8),
    );
    final base = ThemeData(
      platform: app.platform,
      // As large on a computer as on a phone.
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      colorScheme: ColorScheme.fromSeed(
        seedColor: colors.accent,
        brightness: app.brightness,
      ).copyWith(
        primary: colors.accent,
        onPrimary: colors.onAccent,
        primaryContainer: colors.tint,
        onPrimaryContainer: colors.accent,
        secondaryContainer: colors.tint,
        onSecondaryContainer: colors.accent,
        surface: colors.background,
        onSurface: colors.text,
        onSurfaceVariant: colors.muted,
        outline: colors.fieldBorder,
        outlineVariant: colors.line,
        error: colors.error,
      ),
    );
    // These have the font of the platform.
    final texts = base.textTheme;
    final buttonText = texts.labelLarge!.copyWith(
      fontSize: 15,
      fontWeight: FontWeight.w600,
    );

    return base.copyWith(
      scaffoldBackgroundColor: colors.background,
      appBarTheme: AppBarTheme(
        toolbarHeight: 48,
        centerTitle: false,
        titleSpacing: 4,
        backgroundColor: colors.background,
        foregroundColor: colors.text,
        elevation: 0,
        scrolledUnderElevation: 0,
        shape: Border(bottom: BorderSide(color: colors.line)),
        iconTheme: IconThemeData(color: colors.text, size: 22),
        actionsIconTheme: IconThemeData(color: colors.text, size: 22),
        titleTextStyle: texts.titleLarge!.copyWith(
          color: colors.text,
          fontSize: 17,
          fontWeight: FontWeight.w600,
        ),
      ),
      // Otherwise, these colors would come from the app.
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: colors.accent,
        selectionColor: colors.accent.withValues(alpha: 0.3),
        selectionHandleColor: colors.accent,
      ),
      inputDecorationTheme: InputDecorationTheme(
        isDense: true,
        filled: true,
        fillColor: colors.field,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 13,
        ),
        hintStyle: TextStyle(color: colors.muted),
        errorMaxLines: 4,
        border: border(colors.fieldBorder),
        enabledBorder: border(colors.fieldBorder),
        focusedBorder: border(colors.accent, 1.5),
        errorBorder: border(colors.error),
        focusedErrorBorder: border(colors.error, 1.5),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(shape: buttonShape, textStyle: buttonText),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: buttonShape,
          textStyle: buttonText,
          minimumSize: const Size(0, 44),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: colors.text,
        contentTextStyle: texts.bodyMedium!.copyWith(color: colors.background),
        shape: buttonShape,
      ),
    );
  }

  @override
  Widget build(BuildContext context) =>
      Theme(data: _themeOf(context), child: child);
}
