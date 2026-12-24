import 'dart:io';

import 'package:bode1001/app/app.dart';
import 'package:bode1001/app/router.dart';
import 'package:bode1001/data/providers.dart';
import 'package:bode1001/domain/exam_set.dart';
import 'package:bode1001/domain/question.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import 'common/app.dart';

ProviderContainer _container(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(BodeApp)));

Finder _key(String key) => find.byKey(ValueKey(key));

String _text(WidgetTester tester, String key) =>
    tester.widget<Text>(_key(key)).data!;

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('US-59: shuffle a "3 phần" set into four codes, close the app, '
      'and find each part in the table and the preview', (tester) async {
    final dir = await Directory.systemTemp.createTemp('bode_it');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/bode1001.sqlite');
    await pumpBodeApp(tester, databaseFile: file);
    var sets = _container(tester).read(examSetRepositoryProvider);
    const counts = SheetPartCounts(
      multipleChoice: 4,
      trueFalse: 3,
      shortAnswer: 3,
    );
    final set = await sets.createExamSet(
      title: 'Thi thử',
      subject: 'Toán',
      grade: 12,
      kind: ExamSetKind.threeParts,
      partPoints: const PartPoints(part1: 0.25, part2: 1, part3: 0.5),
      partCounts: counts,
    );
    for (var i = 1; i <= 4; i++) {
      await sets.addQuestion(
        set.id,
        content: 'Câu I.$i',
        options: [
          for (var o = 0; o < 4; o++)
            OptionDraft(content: 'I.$i.$o', isCorrect: o == i % 4),
        ],
      );
    }
    for (var i = 1; i <= 3; i++) {
      await sets.addQuestion(
        set.id,
        type: QuestionType.trueFalse,
        content: 'Câu II.$i',
        options: [
          for (var o = 0; o < 4; o++)
            OptionDraft(content: 'II.$i.$o', isCorrect: o < i),
        ],
      );
    }
    for (var i = 1; i <= 2; i++) {
      await sets.addQuestion(
        set.id,
        type: QuestionType.shortAnswer,
        content: 'Câu III.$i',
        options: const [],
        shortAnswers: ['$i,5'],
      );
    }
    _container(tester)
        .read(appRouterProvider)
        .go(AppRoutes.examSetQuestions(set.id));
    await tester.pumpAndSettle();

    // AC4: one question of Phần III is missing.
    expect(find.text('Còn thiếu: Phần III 1 câu.'), findsOneWidget);
    await sets.addQuestion(
      set.id,
      type: QuestionType.shortAnswer,
      content: 'Câu III.3',
      options: const [],
      shortAnswers: ['3,5', '3,50'],
    );
    await tester.pumpAndSettle();

    // Journey 1.
    await _tap(tester, _key('questionListShuffle'));
    await _tap(tester, _key('shuffleCreate'));
    if (find.text('Vẫn tạo').evaluate().isNotEmpty) {
      await _tap(tester, find.text('Vẫn tạo'));
    }
    await _tap(
      tester,
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Trộn đề'),
      ),
    );

    // What is stored is what shows after the app is closed.
    await pumpBodeApp(tester, databaseFile: file);
    sets = _container(tester).read(examSetRepositoryProvider);
    expect((await sets.getExamSet(set.id))!.status, ExamSetStatus.locked);
    final variants = await _container(tester)
        .read(variantRepositoryProvider)
        .watchVariants(set.id)
        .first;
    expect(variants.map((v) => v.code), [101, 102, 103, 104]);
    _container(tester)
        .read(appRouterProvider)
        .go(AppRoutes.examSetQuestions(set.id));
    await tester.pumpAndSettle();
    await _tap(tester, find.byType(Tab).at(1));

    // Journey 3.
    await _tap(tester, find.text('Bảng đáp án'));
    for (final v in variants) {
      for (var r = 0; r < 3; r++) {
        // Statement o of question II.i is Đúng when o < i.
        final question = v.trueFalse!.questionOrder[r] - 4 + 1;
        expect(
          _text(tester, 'answerTableCell-trueFalse-$r-${v.code}'),
          [
            for (final o in v.trueFalse!.statementOrders[r])
              o < question ? 'Đ' : 'S',
          ].join(' '),
        );
        final short = v.shortAnswer!.questionOrder[r] - 7 + 1;
        expect(
          _text(tester, 'answerTableCell-shortAnswer-$r-${v.code}'),
          short == 3 ? '3,5 / 3,50' : '$short,5',
        );
      }
    }

    // Journey 2.
    _container(tester)
        .read(appRouterProvider)
        .go(AppRoutes.variantPreview(set.id, 102));
    await tester.pumpAndSettle();
    final list = find
        .descendant(
          of: _key('variantPreviewPage-102'),
          matching: find.byType(Scrollable),
        )
        .first;
    for (final id in ['I', 'II', 'III']) {
      await tester.scrollUntilVisible(
        _key('variantPreviewQuestion-$id-1'),
        150,
        scrollable: list,
      );
      expect(
        find.descendant(
          of: _key('variantPreviewQuestion-$id-1'),
          matching: find.text('Câu 1'),
        ),
        findsOneWidget,
      );
    }
  });
}
