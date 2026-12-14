import 'package:material_ui/material_ui.dart';

/// Semantic color tokens derived from `design/tokens.json`.
@immutable
class BodeColorTokens extends ThemeExtension<BodeColorTokens> {
  const BodeColorTokens({
    required this.primary,
    required this.primarySoft,
    required this.primaryTint,
    required this.surface,
    required this.background,
    required this.border,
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
    surface: Color(0xFFFFFFFF),
    background: Color(0xFFF6F8FC),
    border: Color(0xFFDCE3F0),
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

  final Color primary;
  final Color primarySoft;
  final Color primaryTint;
  final Color surface;
  final Color background;
  final Color border;
  final Color text;
  final Color textMuted;
  final Color correct;
  final Color correctTint;
  final Color wrong;
  final Color wrongTint;
  final Color review;
  final Color reviewTint;
  final Color cameraBackground;

  @override
  BodeColorTokens copyWith({
    Color? primary,
    Color? primarySoft,
    Color? primaryTint,
    Color? surface,
    Color? background,
    Color? border,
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
      surface: surface ?? this.surface,
      background: background ?? this.background,
      border: border ?? this.border,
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
    return BodeColorTokens(
      primary: Color.lerp(primary, other.primary, t) ?? primary,
      primarySoft: Color.lerp(primarySoft, other.primarySoft, t) ?? primarySoft,
      primaryTint: Color.lerp(primaryTint, other.primaryTint, t) ?? primaryTint,
      surface: Color.lerp(surface, other.surface, t) ?? surface,
      background: Color.lerp(background, other.background, t) ?? background,
      border: Color.lerp(border, other.border, t) ?? border,
      text: Color.lerp(text, other.text, t) ?? text,
      textMuted: Color.lerp(textMuted, other.textMuted, t) ?? textMuted,
      correct: Color.lerp(correct, other.correct, t) ?? correct,
      correctTint: Color.lerp(correctTint, other.correctTint, t) ?? correctTint,
      wrong: Color.lerp(wrong, other.wrong, t) ?? wrong,
      wrongTint: Color.lerp(wrongTint, other.wrongTint, t) ?? wrongTint,
      review: Color.lerp(review, other.review, t) ?? review,
      reviewTint: Color.lerp(reviewTint, other.reviewTint, t) ?? reviewTint,
      cameraBackground:
          Color.lerp(cameraBackground, other.cameraBackground, t) ??
          cameraBackground,
    );
  }
}

/// Builds the Material 3 theme using `design/tokens.json`.
ThemeData buildBodeTheme() {
  const tokens = BodeColorTokens.light;
  final colorScheme = ColorScheme.fromSeed(
    seedColor: tokens.primary,
    primary: tokens.primary,
    surface: tokens.surface,
    error: tokens.wrong,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: tokens.background,
    extensions: const [tokens],
  );
}
