import 'package:bode1001/app/app.dart';
import 'package:bode1001/app/router.dart';
import 'package:bode1001/data/database.dart';
import 'package:bode1001/data/providers.dart';
import 'package:bode1001/data/repositories/exam_set_repository.dart';
import 'package:bode1001/data/repositories/question_bank_repository.dart';
import 'package:bode1001/domain/exam_set.dart';
import 'package:bode1001/domain/question.dart';
import 'package:bode1001/ui/app_button.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/layout_checks.dart';
import '../../support/test_database.dart';
import '../../support/three_part_set.dart';

Finder _key(String key) => find.byKey(Key(key));

Finder _input(String key) =>
    find.descendant(of: _key(key), matching: find.byType(TextField));

Future<void> _open(WidgetTester tester, AppDatabase db, String route) async {
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      overrides: [appDatabaseProvider.overrideWithValue(db)],
      child: const BodeApp(),
    ),
  );
  await settle(tester);
  ProviderScope.containerOf(tester.element(find.byType(BodeApp)))
      .read(appRouterProvider)
      .push(route);
  await settle(tester);
}

/// Scrolls the topmost list down to [finder]; lists build only what shows.
Future<void> _reveal(WidgetTester tester, Finder finder, String list) async {
  final scrollable = find
      .descendant(of: _key(list), matching: find.byType(Scrollable))
      .first;
  if (finder.evaluate().isEmpty) {
    // It may be above what shows.
    tester.state<ScrollableState>(scrollable).position.jumpTo(0);
    await tester.pump();
    await tester.scrollUntilVisible(finder, 150, scrollable: scrollable);
  }
  await tester.ensureVisible(finder);
  await settle(tester);
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  for (final m in tester.stateList<ScaffoldMessengerState>(
    find.byType(ScaffoldMessenger),
  )) {
    m.removeCurrentSnackBar();
  }
  await tester.pump(const Duration(milliseconds: 200));
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await settle(tester);
}

Future<void> _enter(WidgetTester tester, String key, String text) async {
  await _reveal(tester, _key(key), 'examSetForm');
  await tester.enterText(_input(key), text);
  await tester.pump();
}

Future<String> _text(WidgetTester tester, String key) async {
  await _reveal(tester, _key(key), 'examSetForm');
  return tester.widget<TextField>(_input(key)).controller!.text;
}

Future<String> _total(WidgetTester tester) async {
  await _reveal(tester, _key('examSetPartsTotal'), 'examSetForm');
  return tester.widget<Text>(_key('examSetPartsTotal')).data!;
}

Future<void> _pickSubject(WidgetTester tester, String subject) async {
  await _reveal(tester, _key('examSetSubjectField'), 'examSetForm');
  await _tap(tester, _key('examSetSubjectField'));
  await tester.tap(find.text(subject).last);
  await settle(tester);
}

Future<void> _pickKind(WidgetTester tester, String label) async {
  await _reveal(tester, _key('examSetKind'), 'examSetForm');
  await _tap(
    tester,
    find.descendant(of: _key('examSetKind'), matching: find.text(label)),
  );
}

void main() {
  setUpAll(loadAppFonts);

  late AppDatabase db;
  late ExamSetRepository sets;
  setUp(() {
    db = openTestDatabase();
    sets = ExamSetRepository(db);
    addTearDown(db.close);
  });

  Future<List<String>> contents(WidgetTester tester, String id) => runDb(
    tester,
    () async => [
      for (final q in await sets.getQuestions(id)) q.question.content,
    ],
  );

  Future<ExamSet> make(
    WidgetTester tester,
    SheetPartCounts counts, {
    bool fill = false,
  }) => runDb(tester, () async {
    final set = await sets.createExamSet(
      title: 'Đề 3 phần',
      subject: 'Toán',
      kind: ExamSetKind.threeParts,
      partPoints: threePartPoints,
      partCounts: counts,
    );
    if (fill) {
      for (var i = 1; i <= counts.multipleChoice; i++) {
        await sets.addQuestion(set.id, content: 'I.$i', options: mcqOptions);
      }
      for (var i = 1; i <= counts.trueFalse; i++) {
        await sets.addQuestion(
          set.id,
          type: QuestionType.trueFalse,
          content: 'II.$i',
          options: statements,
        );
      }
      for (var i = 1; i <= counts.shortAnswer; i++) {
        await sets.addQuestion(
          set.id,
          type: QuestionType.shortAnswer,
          content: 'III.$i',
          options: const [],
          shortAnswers: ['$i'],
        );
      }
    }
    return set;
  });

  group('form', () {
    testWidgets('US-58 journeys 1–2: "3 phần" fills in the usual numbers, the '
        'total follows every change, and it is saved', (tester) async {
      setPhone(tester);
      await _open(tester, db, AppRoutes.examSetNew);
      await _enter(tester, 'examSetTitleField', 'Thi thử');
      await _pickSubject(tester, 'Vật lý');
      await _pickKind(tester, '3 phần');
      expect(await _text(tester, 'examPartCount.multipleChoice'), '18');
      expect(await _total(tester), contains('10'));
      expect(_key('examSetMaxScoreField'), findsNothing);
      // Untouched numbers follow the subject.
      await _pickSubject(tester, 'Toán');
      for (final (part, count, points) in [
        ('multipleChoice', '12', '0,25'),
        ('trueFalse', '4', '1'),
        ('shortAnswer', '6', '0,5'),
      ]) {
        expect(await _text(tester, 'examPartCount.$part'), count);
        expect(await _text(tester, 'examPartPoints.$part'), points);
      }
      expect(await _total(tester), allOf(contains('22'), contains('10')));

      await _enter(tester, 'examPartPoints.shortAnswer', '0,25');
      expect(await _total(tester), contains('8,5'));
      // Typed numbers stay when the subject changes.
      await _pickSubject(tester, 'Vật lý');
      expect(await _text(tester, 'examPartCount.multipleChoice'), '12');
      expect(await _text(tester, 'examPartPoints.shortAnswer'), '0,25');

      await _tap(tester, _key('examSetSave'));
      final [set] = await runDb(tester, () => db.select(db.examSets).get());
      expect(set.kind, ExamSetKind.threeParts);
      expect(set.partCounts.toString(), '12/4/6');
      expect((set.maxScore, set.questionCount), (8.5, 22));
      // The editor of its first question.
      expect(find.text('Câu 1/12'), findsOneWidget);
      expect(find.textContaining('Phần I ·'), findsOneWidget);
    });

    testWidgets('US-58-AC2 limits of each part; parts may be empty, not all', (
      tester,
    ) async {
      setPhone(tester);
      await _open(tester, db, AppRoutes.examSetNew);
      await _enter(tester, 'examSetTitleField', 'Thi thử');
      await _pickSubject(tester, 'Toán');
      await _pickKind(tester, '3 phần');
      for (final (part, numeral, most) in [
        ('multipleChoice', 'I', 40),
        ('trueFalse', 'II', 8),
        ('shortAnswer', 'III', 6),
      ]) {
        final error = 'Phần $numeral: tối đa $most câu';
        await _enter(tester, 'examPartCount.$part', '${most + 1}');
        expect(
          find.textContaining('tối đa $most'),
          findsWidgets,
          reason: error,
        );
        await _tap(tester, _key('examSetSave'));
        expect(
          await runDb(tester, () => db.select(db.examSets).get()),
          isEmpty,
        );
        await _enter(tester, 'examPartCount.$part', '0');
      }
      await _tap(tester, _key('examSetSave'));
      expect(await runDb(tester, () => db.select(db.examSets).get()), isEmpty);
      await _enter(tester, 'examPartCount.trueFalse', '4');
      expect(await _total(tester), allOf(contains('4'), isNot(contains('10'))));
      await _tap(tester, _key('examSetSave'));
      final [set] = await runDb(tester, () => db.select(db.examSets).get());
      expect(set.partCounts.toString(), '0/4/0');
      expect(set.maxScore, 4);
      // The first question to write is in the only part used.
      expect(find.textContaining('Phần II ·'), findsOneWidget);
      expect(find.text('Câu 1/4'), findsOneWidget);
    });

    testWidgets('US-58-AC4 the kind can change only without questions', (
      tester,
    ) async {
      setPhone(tester);
      SegmentedButton<ExamSetKind> kind() => tester.widget(_key('examSetKind'));
      final empty = await make(tester, threePartCounts);
      await _open(tester, db, AppRoutes.examSetEdit(empty.id));
      expect(kind().onSelectionChanged, isNotNull);

      final filled = await make(tester, threePartCounts, fill: true);
      await _open(tester, db, AppRoutes.examSetEdit(filled.id));
      expect(kind().onSelectionChanged, isNull);
      expect(kind().selected, {ExamSetKind.threeParts});
    });

    testWidgets('lowering counts names the questions deleted, and deletes '
        'only after a yes', (tester) async {
      setPhone(tester);
      final set = await make(tester, threePartCounts, fill: true);
      await _open(tester, db, AppRoutes.examSetEdit(set.id));
      await _enter(tester, 'examPartCount.multipleChoice', '2');
      await _enter(tester, 'examPartCount.shortAnswer', '1');
      await _tap(tester, _key('examSetSave'));
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.textContaining('Phần I:'), findsOneWidget);
      expect(find.textContaining('Phần III:'), findsOneWidget);
      await _tap(tester, find.text('Huỷ'));
      expect(await contents(tester, set.id), hasLength(9));
      await _tap(tester, _key('examSetSave'));
      await _tap(
        tester,
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(FilledButton),
        ),
      );
      expect(await contents(tester, set.id), [
        'I.1',
        'I.2',
        'II.1',
        'II.2',
        'II.3',
        'III.1',
      ]);
    });
  });

  group('question list', () {
    testWidgets('US-58 journey 3: three sections with their own numbers; '
        'results say they are not there yet', (tester) async {
      setPhone(tester);
      final set = await make(
        tester,
        const SheetPartCounts(multipleChoice: 2, trueFalse: 1, shortAnswer: 1),
        fill: true,
      );
      await _open(tester, db, AppRoutes.examSetQuestions(set.id));
      for (final (part, title, progress) in [
        ('multipleChoice', 'Phần I · 4 đáp án', '2/2 câu'),
        ('trueFalse', 'Phần II · Đúng/Sai', '1/1 câu'),
        ('shortAnswer', 'Phần III · Trả lời ngắn', '1/1 câu'),
      ]) {
        expect(find.text(title), findsOneWidget);
        expect(
          tester.widget<Text>(_key('partProgress.$part')).data,
          contains(progress),
        );
        // Full: nothing to add.
        expect(_key('partAdd.$part'), findsNothing);
      }
      expect(_key('questionDragHandleI2'), findsOneWidget);
      expect(_key('questionDragHandleIII1'), findsOneWidget);

      // Every part is full: it can be shuffled (US-59).
      expect(
        tester.widget<AppButton>(_key('questionListShuffle')).onPressed,
        isNotNull,
      );
      await _tap(tester, find.byType(Tab).at(1));
      expect(find.text('Chưa có mã đề'), findsOneWidget);
      await _tap(tester, find.byType(Tab).at(2));
      expect(find.byIcon(Icons.hourglass_empty), findsOneWidget);
    });

    testWidgets('US-58-AC3 dragging past the end of a part stops there', (
      tester,
    ) async {
      setPhone(tester);
      final set = await make(
        tester,
        const SheetPartCounts(multipleChoice: 2, trueFalse: 2),
        fill: true,
      );
      await _open(tester, db, AppRoutes.examSetQuestions(set.id));
      final handle = _key('questionDragHandleI1');
      final gesture = await tester.startGesture(tester.getCenter(handle));
      await tester.pump(const Duration(milliseconds: 100));
      for (var i = 0; i < 8; i++) {
        await gesture.moveBy(const Offset(0, 40));
        await tester.pump(const Duration(milliseconds: 50));
      }
      await gesture.up();
      await settle(tester);
      expect(await contents(tester, set.id), ['I.2', 'I.1', 'II.1', 'II.2']);
    });

    testWidgets('US-58 journey 4: a Đúng/Sai question of the bank lands in '
        'Phần II; a part takes no more than its count', (tester) async {
      setPhone(tester);
      final set = await make(
        tester,
        const SheetPartCounts(multipleChoice: 1, trueFalse: 1, shortAnswer: 1),
      );
      await runDb(tester, () async {
        final bank = QuestionBankRepository(db);
        for (final i in [1, 2]) {
          await bank.addBankQuestion(
            type: QuestionType.trueFalse,
            content: 'Kho II.$i',
            options: statements,
          );
        }
        await sets.addQuestion(set.id, content: 'I.1', options: mcqOptions);
      });
      await _open(tester, db, AppRoutes.examSetQuestions(set.id));
      await _tap(tester, _key('partAdd.trueFalse'));
      // Passages and pasted text have four answers: not for this part.
      expect(find.text('Thêm nhóm câu'), findsNothing);
      await _tap(tester, find.textContaining('kho').last);
      await _tap(tester, find.text('Kho II.1'));
      expect(
        tester.widget<Text>(_key('pickPartRooms')).data,
        contains('Phần II'),
      );
      await _tap(tester, find.text('Kho II.2'));
      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.textContaining('Phần II chỉ còn 1 chỗ'), findsOneWidget);
      await _tap(tester, find.byType(FilledButton).last);
      expect(await contents(tester, set.id), ['I.1', 'Kho II.1']);
    });

    testWidgets('sheets of one more part fit 320 dp at 2.0 text', (
      tester,
    ) async {
      setPhone(tester, logicalSize: const Size(320, 640), textScale: 2);
      final set = await make(
        tester,
        const SheetPartCounts(multipleChoice: 2, trueFalse: 1, shortAnswer: 1),
        fill: true,
      );
      await _open(tester, db, AppRoutes.examSetQuestions(set.id));
      expect(tester.takeException(), isNull);
      await _open(tester, db, AppRoutes.examSetEdit(set.id));
      await _reveal(tester, _key('examSetKind'), 'examSetForm');
      expect(tester.takeException(), isNull);
      expectNoClippedText(tester, within: _key('examSetKind'));
      for (final part in SheetPart.values) {
        await _reveal(
          tester,
          _key('examPartPoints.${part.name}'),
          'examSetForm',
        );
        expect(tester.takeException(), isNull);
        expectNoClippedText(
          tester,
          within: _key('examPartPoints.${part.name}'),
        );
      }
    });
  });

  group('editor', () {
    Future<void> write(WidgetTester tester, String text) async {
      await tester.ensureVisible(_key('questionContent'));
      await tester.enterText(_key('questionContent'), text);
      await tester.pump();
    }

    testWidgets('"Câu tiếp" goes through the parts in order, each with its '
        'own type and numbers', (tester) async {
      setPhone(tester);
      final set = await make(
        tester,
        const SheetPartCounts(multipleChoice: 1, trueFalse: 2, shortAnswer: 1),
      );
      await _open(tester, db, AppRoutes.questionEditor(set.id));
      for (final (part, place) in [
        ('Phần I ·', 'Câu 1/1'),
        ('Phần II ·', 'Câu 1/2'),
        ('Phần II ·', 'Câu 2/2'),
        ('Phần III ·', 'Câu 1/1'),
      ]) {
        expect(find.textContaining(part), findsOneWidget);
        expect(find.text(place), findsOneWidget);
        await write(tester, '$part $place');
        if (part != 'Phần III ·') {
          await _tap(tester, find.textContaining('Câu tiếp'));
        }
      }
      expect(find.textContaining('Câu tiếp'), findsNothing);
      await _tap(tester, find.textContaining('Câu trước'));
      expect(find.text('Câu 2/2'), findsOneWidget);
      expect(find.textContaining('Phần II ·'), findsWidgets);
      final rows = await runDb(tester, () => sets.getQuestions(set.id));
      expect(rows.map((q) => q.question.type), [
        QuestionType.mcq4,
        QuestionType.trueFalse,
        QuestionType.trueFalse,
        QuestionType.shortAnswer,
      ]);
    });

    testWidgets('changing the type moves the question to its part; a full '
        'part says so and nothing changes', (tester) async {
      setPhone(tester);
      final set = await make(
        tester,
        const SheetPartCounts(multipleChoice: 2, trueFalse: 1),
      );
      await _open(tester, db, AppRoutes.questionEditor(set.id));
      Future<void> choose(String type) => _tap(
        tester,
        find.descendant(of: _key('questionType'), matching: find.text(type)),
      );
      await write(tester, 'Một');
      await choose('Trả lời ngắn');
      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.textContaining('Phần I ·'), findsOneWidget);
      await choose('Đúng/Sai');
      expect(find.textContaining('Phần II ·'), findsOneWidget);
      expect(find.text('Câu 1/1'), findsOneWidget);
      expect(find.text('Một'), findsOneWidget);

      await _open(tester, db, AppRoutes.questionEditor(set.id, index: 1));
      expect(find.textContaining('Phần I ·'), findsOneWidget);
      await write(tester, 'Hai');
      await choose('Đúng/Sai');
      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text('Hai'), findsOneWidget);
      expect(find.textContaining('Phần I ·'), findsOneWidget);
      await _open(tester, db, AppRoutes.examSetQuestions(set.id));
      expect(await contents(tester, set.id), ['Hai', 'Một']);
    });

    testWidgets('changing the type and back before it is saved: the full part '
        'the question came from still takes it', (tester) async {
      setPhone(tester);
      final set = await make(
        tester,
        const SheetPartCounts(multipleChoice: 1, trueFalse: 1),
      );
      await runDb(
        tester,
        () => sets.addQuestion(set.id, content: 'Một', options: mcqOptions),
      );
      await _open(tester, db, AppRoutes.questionEditor(set.id));
      Future<void> choose(String type) async {
        // No time passes between the two taps, so nothing is saved yet.
        await tester.tap(
          find.descendant(of: _key('questionType'), matching: find.text(type)),
        );
        await tester.pump();
      }

      await choose('Đúng/Sai');
      expect(find.textContaining('Phần II ·'), findsOneWidget);
      await choose('4 đáp án');
      expect(find.byType(SnackBar), findsNothing);
      expect(find.textContaining('Phần I ·'), findsOneWidget);
      await settle(tester);
      final [row] = await runDb(tester, () => sets.getQuestions(set.id));
      expect(row.question.type, QuestionType.mcq4);
      expect(row.options.map((o) => o.content), ['1', '2', '3', '4']);
    });
  });
}
