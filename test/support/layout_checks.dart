import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show RichText;
import 'package:flutter_test/flutter_test.dart';

/// Fails when any laid-out text is cut: a paragraph got less height or width
/// than its text needs, or hit its `maxLines` (ellipsis/fade counts as cut).
/// [within] limits the check to one part of the screen, such as a sheet.
void expectNoClippedText(WidgetTester tester, {Finder? within}) {
  final problems = <String>[];
  final paragraphs = within == null
      ? tester.allRenderObjects.whereType<RenderParagraph>()
      : find
            .descendant(of: within, matching: find.byType(RichText))
            .evaluate()
            .map((e) => e.renderObject)
            .whereType<RenderParagraph>();
  for (final paragraph in paragraphs) {
    if (!paragraph.attached || !paragraph.hasSize) continue;
    final text = paragraph.text.toPlainText();
    if (text.trim().isEmpty) continue;
    final size = paragraph.size;
    final neededHeight = paragraph.getMinIntrinsicHeight(size.width);
    final longestWord = paragraph.getMinIntrinsicWidth(double.infinity);
    if (paragraph.didExceedMaxLines) {
      problems.add('"$text" exceeds maxLines');
    } else if (neededHeight > size.height + 0.5) {
      problems.add('"$text" needs height $neededHeight, got ${size.height}');
    } else if (paragraph.softWrap && longestWord > size.width + 0.5) {
      problems.add('"$text" needs width $longestWord, got ${size.width}');
    }
  }
  expect(problems, isEmpty, reason: problems.join('\n'));
}

/// Sets a phone-sized test view and system text scale; resets on teardown.
void setPhone(
  WidgetTester tester, {
  Size logicalSize = const Size(390, 844),
  double textScale = 1.0,
  Brightness brightness = Brightness.light,
}) {
  tester.view.devicePixelRatio = 3;
  tester.view.physicalSize = logicalSize * 3;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  tester.platformDispatcher.platformBrightnessTestValue = brightness;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
}

/// Pumps one second of frames. Use instead of `pumpAndSettle` on screens with
/// an endless animation (the loading button in the component gallery).
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

bool _fontsLoaded = false;

/// Loads the bundled Be Vietnam Pro so text measures like on a device (the
/// default test font draws every glyph 1 em wide).
Future<void> loadAppFonts() async {
  if (_fontsLoaded) return;
  final loader = FontLoader('BeVietnamPro');
  for (final file in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    final bytes = File('assets/fonts/BeVietnamPro-$file.ttf').readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
  _fontsLoaded = true;
}
