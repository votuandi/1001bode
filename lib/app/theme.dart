import 'package:material_ui/material_ui.dart';

import '../domain/tag.dart';

/// Font family name registered in `pubspec.yaml` (Be Vietnam Pro, bundled).
const String bodeFontFamily = 'BeVietnamPro';

/// Semantic color tokens derived from `design/tokens.json`.
///
/// `light` mirrors `tokens.json` exactly (checked by `test/app/theme_test.dart`).
/// `dark` is derived for the system dark mode: same roles, lighter accents on a
/// dark surface so text keeps at least 4.5:1 contrast.
@immutable
class BodeColorTokens extends ThemeExtension<BodeColorTokens> {
  const BodeColorTokens({
    required this.primary,
    required this.primarySoft,
    required this.primaryTint,
    required this.accent,
    required this.accentTint,
    required this.onAccent,
    required this.onAccentTint,
    required this.surface,
    required this.background,
    required this.border,
    required this.inputBorder,
    required this.text,
    required this.textMuted,
    required this.correct,
    required this.correctTint,
    required this.wrong,
    required this.wrongTint,
    required this.review,
    required this.reviewTint,
    required this.cameraBackground,
  });

  static const light = BodeColorTokens(
    primary: Color(0xFF1D4ED8),
    primarySoft: Color(0xFFDCE6FD),
    primaryTint: Color(0xFFEEF3FF),
    accent: Color(0xFFFFC72C),
    accentTint: Color(0xFFFFF4CC),
    onAccent: Color(0xFF14213D),
    onAccentTint: Color(0xFF7A5200),
    surface: Color(0xFFFFFFFF),
    background: Color(0xFFF6F8FC),
    border: Color(0xFFDCE3F0),
    // Input and outlined-button border from DS-02/DS-03 (1.5 px #C5D1E8).
    inputBorder: Color(0xFFC5D1E8),
    text: Color(0xFF14213D),
    textMuted: Color(0xFF4A5878),
    correct: Color(0xFF1E7F4F),
    correctTint: Color(0xFFE3F4EA),
    wrong: Color(0xFFC62828),
    wrongTint: Color(0xFFFDECEC),
    review: Color(0xFFB45309),
    reviewTint: Color(0xFFFFF1DC),
    cameraBackground: Color(0xFF0B1220),
  );

  static const dark = BodeColorTokens(
    primary: Color(0xFF9DB8FF),
    primarySoft: Color(0xFF26386B),
    primaryTint: Color(0xFF18243F),
    accent: Color(0xFFFFC72C),
    accentTint: Color(0xFF3A3010),
    onAccent: Color(0xFF14213D),
    onAccentTint: Color(0xFFFFDE85),
    surface: Color(0xFF131B2C),
    background: Color(0xFF0B1220),
    border: Color(0xFF2A3650),
    inputBorder: Color(0xFF4A5878),
    text: Color(0xFFE8EDF7),
    textMuted: Color(0xFFAEB9D0),
    correct: Color(0xFF6FD39A),
    correctTint: Color(0xFF12301F),
    wrong: Color(0xFFFF8A80),
    wrongTint: Color(0xFF3A1517),
    review: Color(0xFFF5B45E),
    reviewTint: Color(0xFF3A2810),
    cameraBackground: Color(0xFF0B1220),
  );

  final Color primary;
  final Color primarySoft;
  final Color primaryTint;
  final Color accent;
  final Color accentTint;
  final Color onAccent;
  final Color onAccentTint;
  final Color surface;
  final Color background;
  final Color border;
  final Color inputBorder;
  final Color text;
  final Color textMuted;
  final Color correct;
  final Color correctTint;
  final Color wrong;
  final Color wrongTint;
  final Color review;
  final Color reviewTint;
  final Color cameraBackground;

  static BodeColorTokens of(BuildContext context) =>
      Theme.of(context).extension<BodeColorTokens>() ?? light;

  @override
  BodeColorTokens copyWith({
    Color? primary,
    Color? primarySoft,
    Color? primaryTint,
    Color? accent,
    Color? accentTint,
    Color? onAccent,
    Color? onAccentTint,
    Color? surface,
    Color? background,
    Color? border,
    Color? inputBorder,
    Color? text,
    Color? textMuted,
    Color? correct,
    Color? correctTint,
    Color? wrong,
    Color? wrongTint,
    Color? review,
    Color? reviewTint,
    Color? cameraBackground,
  }) {
    return BodeColorTokens(
      primary: primary ?? this.primary,
      primarySoft: primarySoft ?? this.primarySoft,
      primaryTint: primaryTint ?? this.primaryTint,
      accent: accent ?? this.accent,
      accentTint: accentTint ?? this.accentTint,
      onAccent: onAccent ?? this.onAccent,
      onAccentTint: onAccentTint ?? this.onAccentTint,
      surface: surface ?? this.surface,
      background: background ?? this.background,
      border: border ?? this.border,
      inputBorder: inputBorder ?? this.inputBorder,
      text: text ?? this.text,
      textMuted: textMuted ?? this.textMuted,
      correct: correct ?? this.correct,
      correctTint: correctTint ?? this.correctTint,
      wrong: wrong ?? this.wrong,
      wrongTint: wrongTint ?? this.wrongTint,
      review: review ?? this.review,
      reviewTint: reviewTint ?? this.reviewTint,
      cameraBackground: cameraBackground ?? this.cameraBackground,
    );
  }

  @override
  BodeColorTokens lerp(BodeColorTokens? other, double t) {
    if (other is! BodeColorTokens) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t) ?? a;
    return BodeColorTokens(
      primary: l(primary, other.primary),
      primarySoft: l(primarySoft, other.primarySoft),
      primaryTint: l(primaryTint, other.primaryTint),
      accent: l(accent, other.accent),
      accentTint: l(accentTint, other.accentTint),
      onAccent: l(onAccent, other.onAccent),
      onAccentTint: l(onAccentTint, other.onAccentTint),
      surface: l(surface, other.surface),
      background: l(background, other.background),
      border: l(border, other.border),
      inputBorder: l(inputBorder, other.inputBorder),
      text: l(text, other.text),
      textMuted: l(textMuted, other.textMuted),
      correct: l(correct, other.correct),
      correctTint: l(correctTint, other.correctTint),
      wrong: l(wrong, other.wrong),
      wrongTint: l(wrongTint, other.wrongTint),
      review: l(review, other.review),
      reviewTint: l(reviewTint, other.reviewTint),
      cameraBackground: l(cameraBackground, other.cameraBackground),
    );
  }
}

/// Foreground and background of one tag colour.
@immutable
class TagColorPair {
  const TagColorPair(this.fg, this.bg);

  /// Dot, chip text, swatch.
  final Color fg;

  /// Chip fill.
  final Color bg;

  static TagColorPair lerp(TagColorPair a, TagColorPair b, double t) =>
      TagColorPair(Color.lerp(a.fg, b.fg, t)!, Color.lerp(a.bg, b.bg, t)!);
}

/// The six tag-group colours (`tagColor` in `design/tokens.json`), looked
/// up by [TagColor]. `light` mirrors the tokens; `dark` keeps the hues with
/// light text on a dark chip.
@immutable
class BodeTagColors extends ThemeExtension<BodeTagColors> {
  const BodeTagColors(this.colors);

  static const light = BodeTagColors({
    TagColor.blue: TagColorPair(Color(0xFF1D4ED8), Color(0xFFDCE6FD)),
    TagColor.teal: TagColorPair(Color(0xFF0F766E), Color(0xFFD5F2EE)),
    TagColor.purple: TagColorPair(Color(0xFF6D28D9), Color(0xFFEDE7FD)),
    TagColor.amber: TagColorPair(Color(0xFF7A5200), Color(0xFFFFF1CC)),
    TagColor.rose: TagColorPair(Color(0xFFBE123C), Color(0xFFFDE4EA)),
    TagColor.slate: TagColorPair(Color(0xFF334155), Color(0xFFE5E9F0)),
  });

  static const dark = BodeTagColors({
    TagColor.blue: TagColorPair(Color(0xFF9DB8FF), Color(0xFF26386B)),
    TagColor.teal: TagColorPair(Color(0xFF6EE7D8), Color(0xFF123B37)),
    TagColor.purple: TagColorPair(Color(0xFFC9B8FF), Color(0xFF34245F)),
    TagColor.amber: TagColorPair(Color(0xFFFFDE85), Color(0xFF3A3010)),
    TagColor.rose: TagColorPair(Color(0xFFFDA4AF), Color(0xFF4A1A26)),
    TagColor.slate: TagColorPair(Color(0xFFCBD5E1), Color(0xFF2A3650)),
  });

  final Map<TagColor, TagColorPair> colors;

  TagColorPair operator [](TagColor color) => colors[color]!;

  static BodeTagColors of(BuildContext context) =>
      Theme.of(context).extension<BodeTagColors>() ?? light;

  @override
  BodeTagColors copyWith({Map<TagColor, TagColorPair>? colors}) =>
      BodeTagColors(colors ?? this.colors);

  @override
  BodeTagColors lerp(BodeTagColors? other, double t) {
    if (other is! BodeTagColors) return this;
    return BodeTagColors({
      for (final c in TagColor.values)
        c: TagColorPair.lerp(this[c], other[c], t),
    });
  }
}

/// Spacing, radius and size tokens from `design/tokens.json`.
@immutable
class BodeSpacing extends ThemeExtension<BodeSpacing> {
  const BodeSpacing();

  static const standard = BodeSpacing();

  // space: [4, 8, 12, 16, 24, 32, 48]
  double get xxs => 4;
  double get xs => 8;
  double get sm => 12;
  double get md => 16;
  double get lg => 24;
  double get xl => 32;
  double get xxl => 48;

  /// Horizontal screen padding (`screen.paddingX`).
  double get screenPaddingX => 16;

  double get radiusChip => 8;
  double get radiusControl => 12;
  double get radiusCard => 16;
  double get radiusSheet => 24;

  double get buttonHeight => 48;
  double get buttonHeightLarge => 52;
  double get inputHeight => 52;

  /// Minimum touch target (`size.touchMin`, 44 pt).
  double get touchMin => 44;
  double get bottomNav => 76;
  double get appBar => 60;

  static BodeSpacing of(BuildContext context) =>
      Theme.of(context).extension<BodeSpacing>() ?? standard;

  @override
  BodeSpacing copyWith() => this;

  @override
  BodeSpacing lerp(BodeSpacing? other, double t) => this;
}

TextStyle _type(double size, double lineHeight, FontWeight weight, Color c) {
  return TextStyle(
    fontFamily: bodeFontFamily,
    fontSize: size,
    height: lineHeight / size,
    fontWeight: weight,
    color: c,
  );
}

/// Text theme from `tokens.json` `type`.
TextTheme _textTheme(BodeColorTokens t) {
  final display = _type(32, 40, FontWeight.w700, t.text);
  final h1 = _type(24, 32, FontWeight.w700, t.text);
  final h2 = _type(20, 28, FontWeight.w700, t.text);
  final h3 = _type(17, 24, FontWeight.w600, t.text);
  final body = _type(16, 24, FontWeight.w400, t.text);
  final small = _type(14, 20, FontWeight.w400, t.textMuted);
  final caption = _type(13, 18, FontWeight.w500, t.textMuted);
  final score = _type(48, 52, FontWeight.w700, t.text);
  final button = _type(16, 24, FontWeight.w600, t.text);
  return TextTheme(
    displayLarge: score,
    displayMedium: score,
    displaySmall: display,
    headlineLarge: display,
    headlineMedium: h1,
    headlineSmall: h1,
    titleLarge: h2,
    titleMedium: h3,
    titleSmall: button.copyWith(fontSize: 14, height: 20 / 14),
    bodyLarge: body,
    bodyMedium: small.copyWith(color: t.text),
    bodySmall: small,
    labelLarge: button,
    labelMedium: caption.copyWith(color: t.text),
    labelSmall: caption,
  );
}

/// Builds the Material 3 theme using `design/tokens.json`.
ThemeData buildBodeTheme({Brightness brightness = Brightness.light}) {
  final t = brightness == Brightness.dark
      ? BodeColorTokens.dark
      : BodeColorTokens.light;
  const s = BodeSpacing.standard;
  final isDark = brightness == Brightness.dark;

  final colorScheme =
      ColorScheme.fromSeed(
        seedColor: BodeColorTokens.light.primary,
        brightness: brightness,
      ).copyWith(
        primary: t.primary,
        onPrimary: isDark ? t.background : t.surface,
        primaryContainer: t.primarySoft,
        onPrimaryContainer: t.text,
        secondary: t.accent,
        onSecondary: t.onAccent,
        secondaryContainer: t.accentTint,
        onSecondaryContainer: t.onAccentTint,
        tertiary: t.accent,
        onTertiary: t.onAccent,
        error: t.wrong,
        onError: isDark ? t.background : t.surface,
        errorContainer: t.wrongTint,
        onErrorContainer: t.wrong,
        surface: t.surface,
        onSurface: t.text,
        onSurfaceVariant: t.textMuted,
        surfaceContainerLowest: t.surface,
        surfaceContainerLow: t.surface,
        surfaceContainer: t.background,
        surfaceContainerHigh: t.primaryTint,
        surfaceContainerHighest: t.primarySoft,
        outline: t.inputBorder,
        outlineVariant: t.border,
      );

  final textTheme = _textTheme(t);
  final controlShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(s.radiusControl),
  );
  final buttonMinSize = Size(s.buttonHeight, s.buttonHeight);
  final buttonPadding = EdgeInsets.symmetric(horizontal: s.lg, vertical: s.xs);

  OutlineInputBorder inputBorder(Color color, double width) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(s.radiusControl),
        borderSide: BorderSide(color: color, width: width),
      );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: colorScheme,
    fontFamily: bodeFontFamily,
    textTheme: textTheme,
    scaffoldBackgroundColor: t.background,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    visualDensity: VisualDensity.standard,
    appBarTheme: AppBarTheme(
      backgroundColor: t.background,
      foregroundColor: t.text,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      toolbarHeight: s.appBar,
      titleTextStyle: textTheme.titleLarge,
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: s.bottomNav,
      backgroundColor: t.surface,
      surfaceTintColor: Colors.transparent,
      indicatorColor: t.primarySoft,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? t.primary
              : t.textMuted,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => textTheme.labelMedium!.copyWith(
          color: states.contains(WidgetState.selected)
              ? t.primary
              : t.textMuted,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w600
              : FontWeight.w500,
        ),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: buttonMinSize,
        padding: buttonPadding,
        shape: controlShape,
        textStyle: textTheme.labelLarge,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: buttonMinSize,
        padding: buttonPadding,
        shape: controlShape,
        foregroundColor: t.primary,
        side: BorderSide(color: t.inputBorder, width: 1.5),
        textStyle: textTheme.labelLarge,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: buttonMinSize,
        padding: EdgeInsets.symmetric(horizontal: s.sm, vertical: s.xs),
        shape: controlShape,
        foregroundColor: t.primary,
        textStyle: textTheme.labelLarge,
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(minimumSize: buttonMinSize),
    ),
    cardTheme: CardThemeData(
      color: t.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(s.radiusCard),
        side: BorderSide(color: t.border),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: t.surface,
      contentPadding: EdgeInsets.symmetric(horizontal: s.md, vertical: 14),
      hintStyle: textTheme.bodyLarge!.copyWith(color: t.textMuted),
      errorStyle: textTheme.bodySmall!.copyWith(color: t.wrong),
      helperStyle: textTheme.bodySmall,
      errorMaxLines: 3,
      helperMaxLines: 3,
      border: inputBorder(t.inputBorder, 1.5),
      enabledBorder: inputBorder(t.inputBorder, 1.5),
      focusedBorder: inputBorder(t.primary, 2),
      errorBorder: inputBorder(t.wrong, 1.5),
      focusedErrorBorder: inputBorder(t.wrong, 2),
      disabledBorder: inputBorder(t.border, 1.5),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: t.surface,
      surfaceTintColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(s.radiusSheet),
      ),
      titleTextStyle: textTheme.titleLarge,
      contentTextStyle: textTheme.bodyLarge!.copyWith(color: t.textMuted),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      insetPadding: EdgeInsets.fromLTRB(s.sm, s.xxs, s.sm, s.sm),
      backgroundColor: isDark ? t.primarySoft : t.text,
      contentTextStyle: textTheme.bodyLarge!.copyWith(
        color: isDark ? t.text : t.surface,
      ),
      actionTextColor: t.accent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(s.radiusControl),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: t.surface,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(s.radiusSheet),
        ),
      ),
    ),
    dividerTheme: DividerThemeData(color: t.border, thickness: 1, space: 1),
    listTileTheme: ListTileThemeData(
      minTileHeight: s.buttonHeight,
      iconColor: t.textMuted,
      titleTextStyle: textTheme.bodyLarge,
      subtitleTextStyle: textTheme.bodySmall,
    ),
    extensions: [t, s, if (isDark) BodeTagColors.dark else BodeTagColors.light],
  );
}
