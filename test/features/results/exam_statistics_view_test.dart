import 'dart:async';
import 'dart:typed_data';

import 'package:bode1001/app/theme.dart';
import 'package:bode1001/data/providers.dart';
import 'package:bode1001/domain/grading.dart';
import 'package:bode1001/domain/question.dart';
import 'package:bode1001/domain/results.dart';
import 'package:bode1001/domain/submission.dart';
import 'package:bode1001/domain/variant.dart';
import 'package:bode1001/features/results/exam_statistics_view.dart';
import 'package:bode1001/features/results/score_export_sheet.dart';
import 'package:bode1001/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/layout_checks.dart';

Future<void> openStats(
  WidgetTester tester, {
  bool missingB = false,
  int choice = 1,
  String student = '123456',
  String content = 'Câu bí mật',
  double score = 0,
  ScoreFileSharerFn? share,
}) async {
  final item = QuestionWithOptions(
    Question(
      id: 'q',
      examSetId: 'set',
      position: 0,
      type: QuestionType.mcq4,
      content: content,
      lockOptionOrder: false,
    ),
    [
      for (final i in [0, if (!missingB) 1, 2, 3])
        AnswerOption(
          id: '$i',
          questionId: 'q',
          originalIndex: i,
          content: '$content $i',
          isCorrect: i == 0,
        ),
    ],
  );
  const variant = Variant(
    id: 'v',
    examSetId: 'set',
    code: 101,
    seed: 0,
    questionOrder: [0],
    optionOrders: [
      [0, 1, 2, 3],
    ],
    answerKey: [0],
    contentHash: 'v',
  );
  final sheet = Submission(
    id: 's',
    variantId: 'v',
    rawMarks: const [],
    studentCode: student,
    score: score,
    status: SubmissionStatus.auto,
    scannedAt: DateTime(2026),
    machineAnswers: [SheetAnswer(choice: choice)],
  );
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      overrides: [
        examSetQuestionsProvider('set')
            .overrideWith((ref) => Stream.value([item])),
        examSetVariantsProvider('set')
            .overrideWith((ref) => Stream.value([variant])),
        if (share != null) scoreFileSharerProvider.overrideWithValue(share),
      ],
      child: MaterialApp(
        theme: buildBodeTheme(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: ExamStatisticsView(
            examSetId: 'set',
            sheets: [GradedSubmission(submission: sheet, variantCode: 101)],
            onBack: () {},
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('US-42-R1 missing B is reported, never labelled with C content', (
    tester,
  ) async {
    await openStats(tester, missingB: true);
    expect(find.textContaining('Thiếu nội dung phương án B'), findsWidgets);
    expect(find.textContaining('B. Câu bí mật 2'), findsNothing);
    await tester.tap(find.byKey(const Key('hardest-0')));
    await tester.pumpAndSettle();
    expect(find.text('B · 100%'), findsOneWidget);
    expect(find.text('Thiếu nội dung phương án B'), findsOneWidget);
  });
  testWidgets('US-42-R1 D stays D when B is missing', (tester) async {
    await openStats(tester, missingB: true, choice: 3);
    expect(find.textContaining('D. Câu bí mật 3'), findsWidgets);
  });
  testWidgets('US-42-R1 shared PNG depends on aggregates only', (tester) async {
    await loadAppFonts();
    Future<Uint8List> capture(
      String student,
      String content,
      double score,
    ) async {
      late Completer<(Uint8List, String, String)> result;
      await openStats(
        tester,
        student: student,
        content: content,
        score: score,
        share: (bytes, name, mime, _) async =>
            result.complete((bytes, name, mime)),
      );
      expect(find.textContaining(content), findsWidgets);
      final button = tester.widget<TextButton>(
        find.ancestor(
          of: find.text('Chia sẻ'),
          matching: find.byWidgetPredicate((w) => w is TextButton),
        ),
      );
      final captured = await tester.runAsync(() async {
        result = Completer<(Uint8List, String, String)>();
        button.onPressed!();
        return result.future.timeout(const Duration(seconds: 5));
      });
      final (bytes, name, mime) = captured!;
      expect(name, 'thong-ke.png');
      expect(mime, 'image/png');
      expect(bytes.take(8), [137, 80, 78, 71, 13, 10, 26, 10]);
      return bytes;
    }

    final first = await capture('123456', 'Nội dung riêng tư', 0);
    expect(
      await capture('987654', 'Đề bí mật khác hẳn', 0),
      orderedEquals(first),
    );
    expect(
      await capture('987654', 'Đề bí mật khác hẳn', 5),
      isNot(orderedEquals(first)),
    );
  });
}
