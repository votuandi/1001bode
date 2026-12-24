import 'package:bode1001/data/repositories/roster_repository.dart';

import 'dart:async';

import 'package:bode1001/app/app.dart';
import 'package:bode1001/app/router.dart';
import 'package:bode1001/data/database.dart';
import 'package:bode1001/data/providers.dart';
import 'package:bode1001/data/repositories/exam_set_repository.dart';
import 'package:bode1001/data/repositories/submission_repository.dart';
import 'package:bode1001/data/repositories/variant_repository.dart';
import 'package:bode1001/domain/exam_set.dart';
import 'package:bode1001/domain/question.dart';
import 'package:bode1001/domain/submission.dart';
import 'package:bode1001/domain/variant.dart';
import 'package:bode1001/features/tags/tag_widgets.dart';
import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/layout_checks.dart';
import '../../support/test_database.dart';

const _options = [
  OptionDraft(content: 'A', isCorrect: true),
  OptionDraft(content: 'B'),
  OptionDraft(content: 'C'),
  OptionDraft(content: 'D'),
];

class _Harness {
  _Harness() : db = openTestDatabase() {
    examSets = ExamSetRepository(db);
    variants = VariantRepository(db);
    submissions = SubmissionRepository(db);
  }

  final AppDatabase db;
  late final ExamSetRepository examSets;
  late final VariantRepository variants;
  late final SubmissionRepository submissions;

  Future<void> pump(WidgetTester tester) async {
    addTearDown(db.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const BodeApp(),
      ),
    );
    await settle(tester);
  }

  Future<ExamSet> draft({int planned = 5, int written = 5}) async {
    final set = await examSets.createExamSet(
      title: 'Đề nháp',
      subject: 'Toán',
      grade: 10,
      durationMin: 15,
      questionCount: planned,
    );
    for (var i = 1; i <= written; i++) {
      await examSets.addQuestion(set.id, content: 'Câu $i', options: _options);
    }
    return set;
  }

  /// Locked set of 2 questions, max 10, with 3 sheets of 1 correct (5 điểm).
  /// [plannedCount] is the stored planned count, which may be missing.
  Future<ExamSet> locked({
    int? plannedCount = 2,
    Set<String> classIds = const {},
  }) async {
    final set = await examSets.createExamSet(
      title: 'Đề đã trộn',
      classIds: classIds,
      subject: 'Toán',
      grade: 10,
      questionCount: plannedCount,
    );
    await examSets.addQuestion(set.id, content: 'Câu 1', options: _options);
    await examSets.addQuestion(set.id, content: 'Câu 2', options: _options);
    final [variant] = await variants.addVariants(set.id, [
      const VariantDraft(
        code: 101,
        seed: 1,
        questionOrder: [0, 1],
        optionOrders: [
          [0, 1, 2, 3],
          [0, 1, 2, 3],
        ],
        answerKey: [0, 0],
        contentHash: 'h',
      ),
    ]);
    for (var i = 0; i < 3; i++) {
      await submissions.addSubmission(
        SubmissionDraft(
          variantId: variant.id,
          studentCode: '00000$i',
          rawMarks: const [],
          score: 5,
          correctCount: 1,
          status: SubmissionStatus.auto,
          scannedAt: DateTime.utc(2026),
        ),
      );
    }
    await examSets.updateExamSet(set.copyWith(status: ExamSetStatus.locked));
    return set;
  }

  Future<List<ExamSet>> sets() => db.select(db.examSets).get();

  Future<ExamSet> set(String id) =>
      (db.select(db.examSets)..where((t) => t.id.equals(id))).getSingle();

  Future<List<String>> questionContents(String examSetId) =>
      (db.select(db.questions)
            ..where((t) => t.examSetId.equals(examSetId))
            ..orderBy([(t) => OrderingTerm.asc(t.position)]))
          .map((q) => q.content)
          .get();

  Future<List<double?>> scores() => db
      .customSelect('SELECT score FROM submission')
      .map((r) => r.read<double?>('score'))
      .get();

  Future<int> questionTotal() async =>
      (await db.customSelect('SELECT COUNT(*) AS c FROM question').getSingle())
          .read<int>('c');
}

Finder _field(String key) =>
    find.descendant(of: find.byKey(Key(key)), matching: find.byType(TextField));

Future<void> _enter(WidgetTester tester, String key, String text) async {
  await tester.enterText(_field(key), text);
  await tester.pump();
}

/// Scrolls the form down to [finder]; what is below the screen is not built.
Future<void> _reveal(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    150,
    scrollable: find
        .descendant(
          of: find.byKey(const Key('examSetForm')),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await settle(tester);
}

Future<void> _save(WidgetTester tester) async {
  await tester.ensureVisible(find.byKey(const Key('examSetSave')));
  await tester.tap(find.byKey(const Key('examSetSave')));
  await settle(tester);
}

Future<void> _pickSubject(WidgetTester tester, String subject) async {
  await tester.tap(find.byKey(const Key('examSetSubjectField')));
  await settle(tester);
  await tester.tap(find.text(subject).last);
  await settle(tester);
}

Future<void> _openEdit(WidgetTester tester, String title) async {
  final card = find.ancestor(of: find.text(title), matching: find.byType(Card));
  await tester.tap(
    find.descendant(of: card.first, matching: find.byIcon(Icons.more_vert)),
  );
  await settle(tester);
  await tester.tap(find.text('Sửa thông tin'));
  await settle(tester);
}

/// The app bar back button (its tooltip is Vietnamese, so `pageBack` misses it).
Future<void> _back(WidgetTester tester) async {
  await tester.tap(find.byType(BackButton));
  await settle(tester);
}

Future<void> _openNew(WidgetTester tester) async {
  await tester.tap(find.text('Tạo bộ đề đầu tiên'));
  await settle(tester);
}

void main() {
  setUpAll(loadAppFonts);
  testWidgets(
    'US-41-R1 class switch requires consent before transferring a score',
    (tester) async {
      setPhone(tester);
      final h = _Harness();
      final repo = RosterRepository(h.db);
      final a = await runDb(
        tester,
        () => repo.save(null, '10A1', [('000001', 'An')]),
      );
      await runDb(tester, () => repo.save(null, '10A2', [('000001', 'Bình')]));
      final set = await runDb(tester, () => h.locked(classIds: {a}));
      await h.pump(tester);
      await _openEdit(tester, 'Đề đã trộn');
      await tester.scrollUntilVisible(
        find.text('10A2'),
        150,
        scrollable: find
            .descendant(
              of: find.byKey(const Key('examSetForm')),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await settle(tester);
      for (final name in ['10A1', '10A2']) {
        final chip = find.widgetWithText(FilterChip, name);
        await Scrollable.ensureVisible(tester.element(chip), alignment: 0.5);
        await settle(tester);
        await tester.tap(chip);
        await settle(tester);
      }
      await _save(tester);
      expect(find.text('Gán lại điểm?'), findsOneWidget);
      await tester.tap(find.text('Huỷ'));
      await settle(tester);
      expect(
        (await runDb(tester, () => repo.roster(set.id))).names['000001'],
        'An',
      );
      await _save(tester);
      await tester.tap(find.text('Gán lại'));
      await settle(tester);
      expect(
        (await runDb(tester, () => repo.roster(set.id))).names['000001'],
        'Bình',
      );
    },
  );

  testWidgets('US-41 assign class through edit form', (tester) async {
    setPhone(tester);
    final h = _Harness();
    final set = await runDb(tester, () => h.draft());
    final repo = RosterRepository(h.db);
    await runDb(tester, () => repo.save(null, '10A1', [('012345', 'An')]));
    await h.pump(tester);
    await _openEdit(tester, 'Đề nháp');
    final chip = find.text('10A1');
    await tester.scrollUntilVisible(
      chip,
      150,
      scrollable: find
          .descendant(
            of: find.byKey(const Key('examSetForm')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await settle(tester);
    await tester.tap(chip);
    await settle(tester);
    await _save(tester);
    expect((await runDb(tester, () => repo.roster(set.id))).names, {
      '012345': 'An',
    });
  });

  testWidgets('new set: focus on name, required errors, then save opens the '
      'questions', (tester) async {
    setPhone(tester);
    final h = _Harness();
    await h.pump(tester);
    await _openNew(tester);

    expect(find.text('Bộ đề mới'), findsOneWidget);
    final title = tester.widget<TextField>(_field('examSetTitleField'));
    expect(title.focusNode?.hasFocus ?? title.autofocus, isTrue);
    expect(find.text('Lưu và soạn câu hỏi'), findsOneWidget);

    await _save(tester);
    expect(find.text('Vui lòng nhập tên bài kiểm tra'), findsOneWidget);
    expect(find.text('Vui lòng chọn môn'), findsOneWidget);
    expect(find.text('Vui lòng nhập số câu'), findsOneWidget);
    expect(await h.sets(), isEmpty);

    await _enter(tester, 'examSetTitleField', 'Kiểm tra 15 phút – Chương 1');
    await _pickSubject(tester, 'Toán');
    await _enter(tester, 'examSetExamPeriodField', ' Kiểm tra 15 phút ');
    await _enter(tester, 'examSetDurationField', '15');
    await _enter(tester, 'examSetQuestionCountField', '20');
    final suggest = find.text('Gắn tag Toán?');
    await _reveal(tester, suggest);
    await tester.tap(suggest);
    await settle(tester);
    expect(suggest, findsNothing);
    expect(find.widgetWithText(InputChip, 'Toán'), findsOneWidget);
    await _save(tester);

    // The question editor of the new set replaced the form (US-11).
    expect(find.text('Câu 1/20'), findsOneWidget);
    final [saved] = await h.sets();
    expect(saved.title, 'Kiểm tra 15 phút – Chương 1');
    expect(saved.subject, 'Toán');
    GoRouter.of(tester.element(find.text('Câu 1/20'))).go(AppRoutes.examSets);
    await settle(tester);
    expect(find.widgetWithText(TagChip, 'Toán'), findsOneWidget);
    expect(saved.durationMin, 15);
    expect(saved.examPeriod, 'Kiểm tra 15 phút');
    expect(saved.questionCount, 20);
    expect(saved.maxScore, 10);
    expect(saved.roundingStep, 0.25);
    expect(saved.status, ExamSetStatus.draft);
  });

  testWidgets('US-10-AC1 checks question count, max score and duration '
      'ranges', (tester) async {
    setPhone(tester);
    final h = _Harness();
    await h.pump(tester);
    await _openNew(tester);

    await _enter(tester, 'examSetQuestionCountField', '70');
    expect(find.text('Tối đa 60 câu'), findsOneWidget);
    await _enter(tester, 'examSetQuestionCountField', '0');
    expect(find.text('Ít nhất 1 câu'), findsOneWidget);
    await _enter(tester, 'examSetQuestionCountField', '60');
    expect(find.text('Tối đa 60 câu'), findsNothing);
    expect(find.text('Ít nhất 1 câu'), findsNothing);

    const scoreError = 'Điểm tối đa phải lớn hơn 0 và không quá 100';
    await _enter(tester, 'examSetMaxScoreField', '0');
    expect(find.text(scoreError), findsOneWidget);
    await _enter(tester, 'examSetMaxScoreField', '101');
    expect(find.text(scoreError), findsOneWidget);
    await _enter(tester, 'examSetMaxScoreField', '100');
    expect(find.text(scoreError), findsNothing);

    const durationError = 'Thời gian từ 1 đến 300 phút';
    await _enter(tester, 'examSetDurationField', '301');
    expect(find.text(durationError), findsOneWidget);
    await _enter(tester, 'examSetDurationField', '0');
    expect(find.text(durationError), findsOneWidget);
    await _enter(tester, 'examSetDurationField', '300');
    expect(find.text(durationError), findsNothing);

    // An out-of-range value blocks saving.
    await _enter(tester, 'examSetTitleField', 'Đề');
    await _pickSubject(tester, 'Toán');
    await _enter(tester, 'examSetQuestionCountField', '61');
    await _save(tester);
    expect(find.text('Bộ đề mới'), findsOneWidget);
    expect(await h.sets(), isEmpty);
  });

  testWidgets('US-10-AC2 shows the points per question as numbers change', (
    tester,
  ) async {
    setPhone(tester);
    final h = _Harness();
    await h.pump(tester);
    await _openNew(tester);

    await _enter(tester, 'examSetQuestionCountField', '20');
    expect(find.text('0,5 điểm mỗi câu'), findsOneWidget);
    await _enter(tester, 'examSetQuestionCountField', '40');
    expect(find.text('0,25 điểm mỗi câu'), findsOneWidget);
    await _enter(tester, 'examSetMaxScoreField', '5');
    expect(find.text('0,13 điểm mỗi câu'), findsOneWidget);
    await tester.tap(find.byTooltip('Tăng').last);
    await tester.pump();
    expect(find.text('0,15 điểm mỗi câu'), findsOneWidget);
  });

  testWidgets('edit from the card menu: prefilled, saved, card shows the new '
      'name', (tester) async {
    setPhone(tester);
    final h = _Harness();
    await h.draft(planned: 5, written: 2);
    await h.pump(tester);
    await _openEdit(tester, 'Đề nháp');

    expect(find.text('Sửa thông tin bộ đề'), findsOneWidget);
    expect(find.text('Đề nháp'), findsOneWidget);
    expect(find.text('Toán'), findsOneWidget);
    expect(find.text('Lớp 10'), findsOneWidget);
    expect(find.text('15'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    expect(find.text('2 điểm mỗi câu'), findsOneWidget);

    await _enter(tester, 'examSetTitleField', 'Đề chương 2');
    await _save(tester);
    expect(find.text('Bộ đề'), findsWidgets);
    expect(find.text('Đề chương 2'), findsOneWidget);
    expect(find.text('Đề nháp'), findsNothing);
  });

  testWidgets('US-19 "Kỳ kiểm tra" is saved, prefilled, and cleared to empty', (
    tester,
  ) async {
    setPhone(tester);
    final h = _Harness();
    final draft = await h.draft(planned: 5, written: 2);
    await h.pump(tester);

    await _openEdit(tester, 'Đề nháp');
    expect(find.text('Kỳ kiểm tra'), findsOneWidget);
    expect(find.text('Ví dụ: Kiểm tra giữa kỳ I'), findsOneWidget);
    await _enter(tester, 'examSetExamPeriodField', 'Kiểm tra giữa kỳ I');
    await _save(tester);
    expect(
      (await runDb(tester, () => h.set(draft.id))).examPeriod,
      'Kiểm tra giữa kỳ I',
    );
    // The "Đã lưu" snackbar would sit over the save button of the next form.
    tester
        .state<ScaffoldMessengerState>(find.byType(ScaffoldMessenger))
        .removeCurrentSnackBar();
    await settle(tester);

    await _openEdit(tester, 'Đề nháp');
    expect(
      tester
          .widget<TextField>(_field('examSetExamPeriodField'))
          .controller!
          .text,
      'Kiểm tra giữa kỳ I',
    );
    await _enter(tester, 'examSetExamPeriodField', '   ');
    await _save(tester);
    expect((await runDb(tester, () => h.set(draft.id))).examPeriod, isNull);
  });

  testWidgets('US-10-AC3 lowering the count below written questions asks to '
      'delete the extra ones at the end', (tester) async {
    setPhone(tester);
    final h = _Harness();
    final set = await h.draft(planned: 5, written: 5);
    await h.pump(tester);
    await _openEdit(tester, 'Đề nháp');

    await _enter(tester, 'examSetQuestionCountField', '3');
    await _save(tester);
    expect(find.text('Xoá 2 câu ở cuối?'), findsOneWidget);
    expect(
      find.text(
        'Bộ đề đã soạn 5 câu. Giảm còn 3 câu sẽ xoá các câu từ câu 4 '
        'đến câu 5.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Huỷ'));
    await settle(tester);
    // Nothing saved, still on the form.
    expect(find.text('Sửa thông tin bộ đề'), findsOneWidget);
    expect(await h.questionTotal(), 5);

    await _save(tester);
    await tester.tap(find.text('Xoá câu thừa'));
    await settle(tester);
    expect(await h.questionContents(set.id), ['Câu 1', 'Câu 2', 'Câu 3']);
    final saved = await h.set(set.id);
    expect(saved.questionCount, 3);
  });

  testWidgets('raising the count or lowering it to the written ones does not '
      'ask', (tester) async {
    setPhone(tester);
    final h = _Harness();
    await h.draft(planned: 10, written: 5);
    await h.pump(tester);
    await _openEdit(tester, 'Đề nháp');
    await _enter(tester, 'examSetQuestionCountField', '5');
    await _save(tester);
    expect(find.textContaining('ở cuối?'), findsNothing);
    expect(await h.questionTotal(), 5);
  });

  testWidgets('locked set: count is locked; changing the max score asks to '
      'rescore and updates graded sheets', (tester) async {
    setPhone(tester);
    final h = _Harness();
    await h.locked();
    await h.pump(tester);
    await _openEdit(tester, 'Đề đã trộn');

    expect(find.text('Bộ đề đã trộn, không đổi được số câu'), findsOneWidget);
    final count = tester.widget<TextField>(_field('examSetQuestionCountField'));
    expect(count.enabled, isFalse);

    await _enter(tester, 'examSetMaxScoreField', '5');
    await _save(tester);
    expect(find.text('Tính lại điểm 3 bài?'), findsOneWidget);
    expect(
      find.textContaining('Điểm tối đa đổi từ 10 thành 5'),
      findsOneWidget,
    );
    await tester.tap(find.text('Huỷ'));
    await settle(tester);
    expect(await h.scores(), [5, 5, 5]);

    await _save(tester);
    await tester.tap(find.text('Đồng ý'));
    await settle(tester);
    expect(await h.scores(), [2.5, 2.5, 2.5]);
  });

  testWidgets('locked set without a planned count still saves and rescores '
      '(no silent no-op on the hidden count check)', (tester) async {
    setPhone(tester);
    final h = _Harness();
    final set = await h.locked(plannedCount: null);
    await h.pump(tester);
    await _openEdit(tester, 'Đề đã trộn');

    await _enter(tester, 'examSetMaxScoreField', '5');
    await _save(tester);
    expect(find.text('Tính lại điểm 3 bài?'), findsOneWidget);
    await tester.tap(find.text('Đồng ý'));
    await settle(tester);
    expect(await h.scores(), [2.5, 2.5, 2.5]);
    final saved = await h.set(set.id);
    expect(saved.maxScore, 5);
    expect(saved.questionCount, isNull);
  });

  testWidgets('locked set: changing only the rounding asks to rescore too', (
    tester,
  ) async {
    setPhone(tester);
    final h = _Harness();
    await h.locked();
    await h.pump(tester);
    await _openEdit(tester, 'Đề đã trộn');
    await _reveal(tester, find.text('0,1'));
    await tester.tap(find.text('0,1'));
    await tester.pump();
    await _save(tester);
    expect(find.text('Tính lại điểm 3 bài?'), findsOneWidget);
    expect(
      find.textContaining('Làm tròn điểm đổi từ 0,25 thành 0,1'),
      findsOneWidget,
    );
  });

  testWidgets('US-10-AC4 leaving with unsaved changes asks "Bỏ thay đổi?"', (
    tester,
  ) async {
    setPhone(tester);
    final h = _Harness();
    await h.draft(planned: 5, written: 0);
    await h.pump(tester);

    // No change: back leaves without asking.
    await _openEdit(tester, 'Đề nháp');
    await _back(tester);
    await settle(tester);
    expect(find.text('Bỏ thay đổi?'), findsNothing);
    expect(find.text('Sửa thông tin bộ đề'), findsNothing);

    await _openEdit(tester, 'Đề nháp');
    await _enter(tester, 'examSetTitleField', 'Tên khác');
    await _back(tester);
    await settle(tester);
    expect(find.text('Bỏ thay đổi?'), findsOneWidget);
    await tester.tap(find.text('Ở lại'));
    await settle(tester);
    expect(find.text('Sửa thông tin bộ đề'), findsOneWidget);
    expect(find.text('Tên khác'), findsOneWidget);

    // Android system back asks too.
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.text('Bỏ thay đổi?'), findsOneWidget);
    await tester.tap(find.text('Bỏ thay đổi'));
    await settle(tester);
    expect(find.text('Sửa thông tin bộ đề'), findsNothing);
    expect(find.text('Đề nháp'), findsOneWidget);
    final [set] = await h.sets();
    expect(set.title, 'Đề nháp');
  });

  testWidgets('new form with something typed asks before leaving', (
    tester,
  ) async {
    setPhone(tester);
    final h = _Harness();
    await h.pump(tester);
    await _openNew(tester);
    await _enter(tester, 'examSetTitleField', 'Đề');
    await _back(tester);
    await settle(tester);
    expect(find.text('Bỏ thay đổi?'), findsOneWidget);
  });

  testWidgets('fits a 320 dp screen at 2× system text', (tester) async {
    setPhone(tester, logicalSize: const Size(320, 640), textScale: 2);
    final h = _Harness();
    final set = await h.locked();
    await h.pump(tester);
    // At this size the floating button covers the card menu; open directly.
    unawaited(
      GoRouter.of(tester.element(find.byType(Scaffold).first))
          .push(AppRoutes.examSetEdit(set.id)),
    );
    await settle(tester);
    expect(find.text('Sửa thông tin bộ đề'), findsOneWidget);
    expect(tester.takeException(), isNull);
    final form = find.byKey(const Key('examSetForm'));
    for (var i = 0; i < 6; i++) {
      expectNoClippedText(tester);
      await tester.drag(form, const Offset(0, -300));
      await settle(tester);
    }
    expect(tester.takeException(), isNull);
  });
}
