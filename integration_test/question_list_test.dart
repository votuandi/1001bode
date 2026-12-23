import 'dart:io';

import 'package:bode1001/app/app.dart';
import 'package:bode1001/app/router.dart';
import 'package:bode1001/data/providers.dart';
import 'package:bode1001/data/repositories/exam_set_repository.dart';
import 'package:bode1001/domain/exam_set.dart';
import 'package:bode1001/domain/question.dart';
import 'package:bode1001/domain/variant_plan.dart';
import 'package:bode1001/domain/variant_preview.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import 'common/app.dart';

ProviderContainer _container(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(BodeApp)));

ExamSetRepository _repo(WidgetTester tester) =>
    _container(tester).read(examSetRepositoryProvider);

const _options = [
  OptionDraft(content: 'x ≥ 1'),
  OptionDraft(content: 'x > 1', isCorrect: true),
  OptionDraft(content: 'x ≤ 1'),
  OptionDraft(content: 'x < 1'),
];

Future<void> _openList(WidgetTester tester, String id) async {
  _container(tester).read(appRouterProvider).go(AppRoutes.examSetQuestions(id));
  await tester.pumpAndSettle();
}

Future<List<String>> _contents(WidgetTester tester, String id) async => [
  for (final q in await _repo(tester).getQuestions(id)) q.question.content,
];

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'US-40 keeps four questions together through reorder, undo and shuffle',
    (tester) async {
      await pumpBodeApp(tester);
      final repo = _repo(tester);
      final set = await repo.createExamSet(
        title: 'Đề đọc hiểu',
        questionCount: 5,
      );
      await repo.addQuestion(set.id, content: 'Câu riêng', options: _options);
      await _openList(tester, set.id);
      for (final target in [
        find.byKey(const Key('questionListAdd')),
        find.text('Thêm nhóm câu'),
      ]) {
        await tester.tap(target);
        await tester.pumpAndSettle();
      }
      await tester.enterText(find.byType(TextField).first, 'Đoạn văn chung');
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Tạo nhóm'));
      await tester.tap(find.text('Tạo nhóm'));
      await tester.pumpAndSettle();
      expect(find.text('Đoạn văn chung'), findsOneWidget);
      await repo.moveQuestion(set.id, from: 1, to: 0);
      final rows = await repo.getQuestions(set.id);
      expect(rows.last.question.content, 'Câu riêng');
      for (final (i, row) in rows.take(4).indexed) {
        await repo.updateQuestion(
          row.question.copyWith(content: 'Câu đọc hiểu $i'),
          _options,
        );
      }
      final removed = (await repo.removeQuestion(rows[1].question.id))!;
      await repo.restoreQuestion(removed);
      final questions = await repo.getQuestions(set.id);
      final variants = _container(tester).read(variantRepositoryProvider);
      final plan = await variants.planVariants(
        set.id,
        const ShuffleSettings(count: 4, startCode: 101),
      );
      final saved = await variants.saveVariants(set.id, plan);
      for (final v in saved) {
        final printed = previewVariant(v, questions);
        final first = printed.indexWhere((q) => q.passage != null);
        expect(printed[first].passage, (
          text: 'Đoạn văn chung',
          first: first + 1,
          last: first + 4,
        ));
        expect(printed.skip(first).take(4).map((q) => q.originalPosition), [
          0,
          1,
          2,
          3,
        ]);
      }
      await expectLater(
        repo.updateQuestionGroup(
          set.id,
          rows.first.question.groupId!,
          passage: 'Đổi',
          shuffleWithinGroup: true,
        ),
        throwsStateError,
      );
      await tester.pumpAndSettle();
    },
  );

  testWidgets('US-51 saves from locked set and explicitly saves again', (
    tester,
  ) async {
    await pumpBodeApp(tester);
    final repo = _repo(tester);
    final set = await repo.createExamSet(title: 'Đề', questionCount: 1);
    await repo.addQuestion(set.id, content: 'Câu khoá', options: _options);
    await repo.updateExamSet(
      (await repo.getExamSet(set.id))!.copyWith(status: ExamSetStatus.locked),
    );
    await _openList(tester, set.id);
    await tester.longPress(find.text('Câu khoá'));
    await tester.pumpAndSettle();
    Future<void> tap(String label) async {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }

    await tap('Lưu vào kho');
    await tap('Lưu 1 câu');
    final first = (await repo.getQuestions(set.id))
        .single
        .question
        .sourceBankId;
    expect(first, isNotNull);
    await tester.tap(find.byTooltip('Thêm thao tác'));
    await tester.pumpAndSettle();
    await tap('Lưu cả bộ đề vào kho');
    await tap('Vẫn lưu thành câu mới');
    await tap('Lưu 1 câu');
    expect(
      (await repo.getQuestions(set.id)).single.question.sourceBankId,
      isNot(first),
    );
    expect(
      await _container(tester)
          .read(questionBankRepositoryProvider)
          .filterByTags({}),
      hasLength(2),
    );
  });
  testWidgets('US-50 copies only new questions into an unlocked set', (
    tester,
  ) async {
    await pumpBodeApp(tester);
    final bank = _container(tester).read(questionBankRepositoryProvider);
    final repo = _repo(tester);
    final set = await repo.createExamSet(title: 'Đề', questionCount: 3);
    await repo.addQuestion(set.id, content: 'Câu cũ', options: _options);
    await bank.addBankQuestion(content: 'Câu cũ', options: _options);
    final q = await bank.addBankQuestion(
      content: 'Câu mới',
      options: _options,
      lockOptionOrder: true,
    );
    await _openList(tester, set.id);
    for (final target in [
      find.byKey(const Key('questionListAdd')),
      find.text('Chọn từ kho câu hỏi'),
      find.text('Chọn ngẫu nhiên'),
      find.text('Thêm 1 câu vào đề'),
    ]) {
      await tester.tap(target);
      await tester.pumpAndSettle();
    }
    final rows = await repo.getQuestions(set.id);
    expect(rows, hasLength(2));
    expect(rows.last.question.sourceBankId, q.id);
    expect(rows.last.question.lockOptionOrder, isTrue);
    expect(rows.last.options[1].isCorrect, isTrue);
    expect(await bank.countExamSetsUsing(q.id), 1);
    await repo.updateExamSet(set.copyWith(status: ExamSetStatus.locked));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('questionListAdd')), findsNothing);
  });

  testWidgets('US-13: drag to reorder is stored, swipe deletes with undo, '
      'no more than "Số câu", a locked set is read-only', (tester) async {
    final dir = await Directory.systemTemp.createTemp('bode_it');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/bode1001.sqlite');

    await pumpBodeApp(tester, databaseFile: file);
    final repo = _repo(tester);
    final set = await repo.createExamSet(
      title: 'Kiểm tra 15 phút – Chương 1',
      subject: 'Toán',
      questionCount: 4,
    );
    for (var i = 1; i <= 3; i++) {
      await repo.addQuestion(set.id, content: 'Câu số $i', options: _options);
    }
    await _openList(tester, set.id);
    expect(find.text('Câu hỏi 3/4'), findsOneWidget);
    expect(find.text('Còn 1 câu chưa soạn.'), findsOneWidget);

    // AC1: drag question 1 onto the place of question 3.
    final distance =
        tester.getCenter(find.text('Câu số 3')).dy -
        tester.getCenter(find.text('Câu số 1')).dy;
    final gesture = await tester.startGesture(
      tester.getCenter(find.byKey(const Key('questionDragHandle1'))),
    );
    await tester.pump(const Duration(milliseconds: 100));
    for (var i = 0; i < 10; i++) {
      await gesture.moveBy(Offset(0, distance / 10));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await gesture.up();
    await tester.pumpAndSettle();
    expect(await _contents(tester, set.id), [
      'Câu số 2',
      'Câu số 3',
      'Câu số 1',
    ]);

    // Journey 3: swipe left deletes, "Hoàn tác" restores.
    await tester.fling(find.text('Câu số 3'), const Offset(-600, 0), 1500);
    await tester.pumpAndSettle();
    expect(find.text('Đã xoá câu 2'), findsOneWidget);
    expect(await _contents(tester, set.id), ['Câu số 2', 'Câu số 1']);
    await tester.tap(find.text('Hoàn tác'));
    await tester.pumpAndSettle();
    expect(await _contents(tester, set.id), [
      'Câu số 2',
      'Câu số 3',
      'Câu số 1',
    ]);

    // AC2: the fourth question fills the set; "Thêm câu" then refuses.
    await repo.addQuestion(set.id, content: 'Câu số 4', options: _options);
    await tester.pumpAndSettle();
    expect(find.text('Câu hỏi 4/4'), findsOneWidget);
    await tester.tap(find.byKey(const Key('questionListAdd')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Đã đủ 4 câu.'), findsOneWidget);
    expect(await _contents(tester, set.id), hasLength(4));

    // AC3: once locked, no drag, delete or add; "Nhân bản để sửa" instead.
    final stored = (await repo.getExamSet(set.id))!;
    await repo.updateExamSet(stored.copyWith(status: ExamSetStatus.locked));
    await tester.pumpAndSettle();
    expect(find.text('Đã khoá'), findsOneWidget);
    expect(find.byKey(const Key('questionDragHandle1')), findsNothing);
    expect(find.byKey(const Key('questionListAdd')), findsNothing);
    // The snackbar is a Dismissible too: look only inside the list.
    expect(
      find.descendant(
        of: find.byType(TabBarView),
        matching: find.byType(Dismissible),
      ),
      findsNothing,
    );
    await tester.tap(find.byKey(const Key('questionListDuplicate')));
    await tester.pumpAndSettle();
    expect(find.text('Kiểm tra 15 phút – Chương 1 (bản sao)'), findsOneWidget);
    expect(find.byKey(const Key('questionDragHandle1')), findsOneWidget);
  });
}
