import 'package:bode1001/app/theme.dart';
import 'package:bode1001/l10n/app_localizations.dart';
import 'package:bode1001/ui/labeled_text_field.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _wrap(Widget child) => MaterialApp(
  theme: buildBodeTheme(),
  locale: const Locale('vi'),
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  home: Scaffold(
    body: Padding(padding: const EdgeInsets.all(16), child: child),
  ),
);

SemanticsNode _fieldNode(WidgetTester tester) {
  final node = tester.getSemantics(find.byType(EditableText));
  return node;
}

void main() {
  testWidgets('screen readers announce the label as the text field name', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      _wrap(
        const LabeledTextField(
          label: 'Tên bài kiểm tra',
          isRequired: true,
          hintText: 'Ví dụ: Kiểm tra 15 phút',
        ),
      ),
    );

    final node = _fieldNode(tester);
    final data = node.getSemanticsData();
    expect(data.flagsCollection.isTextField, isTrue);
    expect(data.label, contains('Tên bài kiểm tra'));
    expect(data.label, contains('bắt buộc'));
    // The visual label is not a separate node a reader would stop on.
    expect(find.bySemanticsLabel('Tên bài kiểm tra *'), findsNothing);
    expect(find.bySemanticsLabel(RegExp(r'^Tên bài kiểm tra$')), findsNothing);
    semantics.dispose();
  });

  testWidgets('optional field has no "bắt buộc" in its name', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(_wrap(const LabeledTextField(label: 'Số câu')));

    final data = _fieldNode(tester).getSemanticsData();
    expect(data.flagsCollection.isTextField, isTrue);
    expect(data.label, contains('Số câu'));
    expect(data.label, isNot(contains('bắt buộc')));
    semantics.dispose();
  });
}
