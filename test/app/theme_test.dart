import 'dart:convert';
import 'dart:io';

import 'package:bode1001/app/theme.dart';
import 'package:bode1001/domain/tag.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

String _hex(Color c) =>
    '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

void main() {
  final tokens = jsonDecode(
    File('design/tokens.json').readAsStringSync(),
  ) as Map<String, dynamic>;

  test('light color tokens match design/tokens.json', () {
    final colors = (tokens['color'] as Map<String, dynamic>)
        .cast<String, String>();
    const t = BodeColorTokens.light;
    final actual = {
      'primary': t.primary,
      'text': t.text,
      'primarySoft': t.primarySoft,
      'primaryTint': t.primaryTint,
      'accent': t.accent,
      'accentTint': t.accentTint,
      'onAccentTint': t.onAccentTint,
      'surface': t.surface,
      'background': t.background,
      'border': t.border,
      'textMuted': t.textMuted,
      'correct': t.correct,
      'correctTint': t.correctTint,
      'wrong': t.wrong,
      'wrongTint': t.wrongTint,
      'review': t.review,
      'reviewTint': t.reviewTint,
      'cameraBackground': t.cameraBackground,
    };
    expect(actual.keys.toSet(), colors.keys.toSet());
    for (final entry in actual.entries) {
      expect(_hex(entry.value), colors[entry.key], reason: entry.key);
    }
  });

  test('tag colours match tagColor in design/tokens.json', () {
    final tagColors = tokens['tagColor'] as Map<String, dynamic>;
    expect(TagColor.values.map((c) => c.name).toSet(), tagColors.keys.toSet());
    for (final color in TagColor.values) {
      final pair = BodeTagColors.light[color];
      final expected = tagColors[color.name] as Map<String, dynamic>;
      expect(_hex(pair.fg), expected['fg'], reason: '${color.name}.fg');
      expect(_hex(pair.bg), expected['bg'], reason: '${color.name}.bg');
    }
  });

  test('spacing and size tokens match design/tokens.json', () {
    const s = BodeSpacing.standard;
    expect(tokens['space'], [s.xxs, s.xs, s.sm, s.md, s.lg, s.xl, s.xxl]);
    final radius = tokens['radius'] as Map<String, dynamic>;
    expect(radius['chip'], s.radiusChip);
    expect(radius['control'], s.radiusControl);
    expect(radius['card'], s.radiusCard);
    expect(radius['sheet'], s.radiusSheet);
    final size = tokens['size'] as Map<String, dynamic>;
    expect(size['buttonHeight'], s.buttonHeight);
    expect(size['buttonHeightLarge'], s.buttonHeightLarge);
    expect(size['touchMin'], s.touchMin);
    expect(size['bottomNav'], s.bottomNav);
    expect(size['appBar'], s.appBar);
  });

  test('type scale uses Be Vietnam Pro with tokens.json sizes', () {
    final theme = buildBodeTheme();
    final type = tokens['type'] as Map<String, dynamic>;
    void check(TextStyle? style, String key) {
      final spec = type[key] as Map<String, dynamic>;
      expect(style!.fontFamily, bodeFontFamily, reason: key);
      expect(style.fontSize, (spec['size'] as num).toDouble(), reason: key);
      expect(
        style.fontSize! * style.height!,
        closeTo((spec['lineHeight'] as num).toDouble(), 0.01),
        reason: key,
      );
      expect(style.fontWeight!.value, spec['weight'], reason: key);
    }

    check(theme.textTheme.headlineLarge, 'display');
    check(theme.textTheme.headlineMedium, 'h1');
    check(theme.textTheme.titleLarge, 'h2');
    check(theme.textTheme.titleMedium, 'h3');
    check(theme.textTheme.bodyLarge, 'body');
    check(theme.textTheme.bodySmall, 'small');
    check(theme.textTheme.labelSmall, 'caption');
    check(theme.textTheme.displayLarge, 'score');
  });

  test('dark theme keeps readable contrast for text roles', () {
    double luminance(Color c) => c.computeLuminance();
    double contrast(Color a, Color b) {
      final la = luminance(a), lb = luminance(b);
      final hi = la > lb ? la : lb, lo = la > lb ? lb : la;
      return (hi + 0.05) / (lo + 0.05);
    }

    for (final t in [BodeColorTokens.light, BodeColorTokens.dark]) {
      for (final fg in [t.text, t.textMuted, t.primary, t.correct, t.wrong]) {
        expect(contrast(fg, t.surface), greaterThanOrEqualTo(4.5));
        expect(contrast(fg, t.background), greaterThanOrEqualTo(4.5));
      }
      expect(contrast(t.onAccent, t.accent), greaterThanOrEqualTo(4.5));
    }
    expect(
      buildBodeTheme(brightness: Brightness.dark).brightness,
      Brightness.dark,
    );
  });

  test(
    'every font weight in tokens.json has a bundled Be Vietnam Pro file',
    () {
      final pubspec = File('pubspec.yaml').readAsLinesSync();
      final family = pubspec.indexWhere(
        (l) => l.trim() == '- family: $bodeFontFamily',
      );
      expect(family, isNonNegative);
      final bundled = <int, String>{};
      String? asset;
      for (final line in pubspec.skip(family + 1)) {
        final t = line.trim();
        if (t.startsWith('- family:') || !line.startsWith('    ')) break;
        if (t.startsWith('- asset:')) asset = t.substring(8).trim();
        if (t.startsWith('weight:')) {
          bundled[int.parse(t.substring(7).trim())] = asset!;
        }
      }
      final weights =
          ((tokens['font'] as Map<String, dynamic>)['weights'] as List<dynamic>)
              .cast<int>();
      for (final weight in weights) {
        expect(bundled, contains(weight), reason: 'weight $weight');
        expect(
          File(bundled[weight]!).existsSync(),
          isTrue,
          reason: bundled[weight],
        );
      }
    },
  );
}
