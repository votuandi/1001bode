import 'dart:io';
import 'dart:typed_data';

import 'package:bode1001/app/app.dart';
import 'package:bode1001/data/database.dart';
import 'package:bode1001/data/providers.dart';
import 'package:bode1001/data/question_images.dart';
import 'package:bode1001/data/repositories/exam_set_repository.dart';
import 'package:bode1001/data/repositories/submission_repository.dart';
import 'package:bode1001/data/repositories/tag_repository.dart';
import 'package:bode1001/data/repositories/variant_repository.dart';
import 'package:bode1001/domain/exam_set.dart';
import 'package:bode1001/domain/question.dart';
import 'package:bode1001/domain/submission.dart';
import 'package:bode1001/domain/variant.dart';
import 'package:bode1001/features/exam_set/exam_set_card.dart';
import 'package:bode1001/features/tags/tag_widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/layout_checks.dart';
import '../../support/test_database.dart';

const _options = [
  OptionDraft(content: 'A', isCorrect: true),
  OptionDraft(content: 'B'),
  OptionDraft(content: 'C'),
  OptionDraft(content: 'D'),
];

/// Fixed "now" for the app and for seeding: 17/12/2026 10:00 local time.
final _now = DateTime(2026, 12, 17, 10);

/// Records which illustration files would be deleted (no disk I/O).
class _RecordingImages implements QuestionImageStore {
  final deleted = <String>[];

  @override
  Future<String> importImage(Uint8List bytes) => throw UnimplementedError();

  @override
  Future<File> resolve(String path) async => File('/nonexistent/$path');

  @override
  Future<void> deleteUnused(Iterable<String?> paths) async {
    deleted.addAll(paths.whereType<String>());
  }

  @override
  Future<int> deleteOrphans() async => 0;
}

class _Harness {
  _Harness() : db = openTestDatabase() {
    examSets = ExamSetRepository(db, clock: () => clock, images: images);
    variants = VariantRepository(db);
    submissions = SubmissionRepository(db);
  }

  final AppDatabase db;
  final images = _RecordingImages();
  DateTime clock = _now;
  late final ExamSetRepository examSets;
  late final VariantRepository variants;
  late final SubmissionRepository submissions;

  Future<void> pump(WidgetTester tester) async {
    addTearDown(db.close);
    clock = _now;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          examSetRepositoryProvider.overrideWithValue(examSets),
          clockProvider.overrideWithValue(() => _now),
        ],
        child: const BodeApp(),
      ),
    );
    await settle(tester);
  }

  /// A draft with [written] of 40 planned questions, edited at [at].
  Future<ExamSet> draft(String title, {int written = 1, DateTime? at}) async {
    clock = at ?? _now.subtract(const Duration(hours: 2));
    final set = await examSets.createExamSet(
      title: title,
      subject: 'Vật lý',
      grade: 11,
      questionCount: 40,
    );
    for (var i = 0; i < written; i++) {
      await examSets.addQuestion(set.id, content: 'Câu $i', options: _options);
    }
    return set;
  }

  /// A shuffled set: 2 questions, 2 variants, 3 graded sheets, edited
  /// yesterday.
  Future<ExamSet> shuffled(String title) async {
    clock = _now.subtract(const Duration(days: 1));
    final set = await examSets.createExamSet(
      title: title,
      subject: 'Toán',
      grade: 10,
      questionCount: 2,
    );
    await examSets.addQuestion(set.id, content: 'Câu 1', options: _options);
    await examSets.addQuestion(set.id, content: 'Câu 2', options: _options);
    final saved = await variants.addVariants(set.id, [
      for (final code in [101, 102])
        VariantDraft(
          code: code,
          seed: code,
          questionOrder: const [1, 0],
          optionOrders: const [
            [3, 2, 1, 0],
            [0, 1, 2, 3],
          ],
          answerKey: const [3, 0],
          contentHash: 'h',
        ),
    ]);
    for (final (i, variant) in [saved[0], saved[0], saved[1]].indexed) {
      await submissions.addSubmission(
        SubmissionDraft(
          variantId: variant.id,
          studentCode: '00000$i',
          rawMarks: const [
            [0.9, 0, 0, 0],
            [0, 0.9, 0, 0],
          ],
          score: 5,
          correctCount: 1,
          status: SubmissionStatus.auto,
          scannedAt: _now,
        ),
      );
    }
    await examSets.updateExamSet(set.copyWith(status: ExamSetStatus.locked));
    return set;
  }

  Future<Map<String, int>> counts() async => {
    for (final t in ['exam_set', 'question', 'option', 'variant', 'submission'])
      t: (await db.customSelect('SELECT COUNT(*) AS c FROM "$t"').getSingle())
          .read<int>('c'),
  };
}

Finder _card(String title) =>
    find.ancestor(of: find.text(title), matching: find.byType(ExamSetCard));

Finder _inCard(String title, Finder finder) =>
    find.descendant(of: _card(title), matching: finder);

Future<void> _pickAction(
  WidgetTester tester,
  String title,
  String action,
) async {
  await tester.tap(_inCard(title, find.byTooltip('Thêm thao tác')));
  await settle(tester);
  await tester.tap(find.text(action));
  await settle(tester);
}

List<String> _cardTitles(WidgetTester tester) => [
  for (final card in tester.widgetList<ExamSetCard>(find.byType(ExamSetCard)))
    card.summary.examSet.title,
];

void main() {
  setUpAll(loadAppFonts);
  testWidgets(
    'US-52-AC1/2/4 locked set can move to a section and filter grading',
    (tester) async {
      setPhone(tester);
      final h = _Harness();
      await runDb(tester, () async {
        await h.shuffled('A');
        await h.shuffled('B');
      });
      await h.pump(tester);
      Future<void> tap(Finder f) async {
        await tester.ensureVisible(f);
        await tester.pump();
        await tester.tap(f);
        await settle(tester);
      }

      await _pickAction(tester, 'A', 'Gắn tag');
      await tap(find.widgetWithText(FilterChip, 'Lớp 6'));
      await tap(find.byKey(const Key('tagPickerDone')));
      expect(_inCard('A', find.text('Lớp 6')), findsOneWidget);
      await tap(find.byKey(const Key('bankFilterChip')));
      await tap(find.widgetWithText(ChoiceChip, 'Khối lớp'));
      await tap(find.byKey(const Key('bankFilterApply')));
      expect(find.text('Lớp 6'), findsOneWidget);
      expect(_inCard('A', find.text('Lớp 6')), findsNothing);
      expect(find.text('Chưa gắn khối lớp'), findsOneWidget);
      await tap(find.text('Chấm bài'));
      expect(find.text('B'), findsOneWidget);
      await tap(find.byKey(const Key('bankFilterChip')));
      await tap(find.widgetWithText(FilterChip, 'Lớp 6'));
      await tap(find.byKey(const Key('bankFilterApply')));
      expect(find.text('A'), findsOneWidget);
      expect(find.text('B'), findsNothing);
    },
  );

  testWidgets('US-52 card limits visible tags to three before overflow', (
    tester,
  ) async {
    setPhone(tester, logicalSize: const Size(320, 844), textScale: 2);
    final h = _Harness();
    await runDb(tester, () async {
      final set = await h.draft('A');
      final tags = TagRepository(h.db);
      final subjects = (await tags.watchTagGroups().first).firstWhere(
        (g) => g.group.name == 'Môn học',
      );
      await tags.setExamSetTags(
        set.id,
        subjects.tags.take(5).map((t) => t.id).toSet(),
      );
    });
    await h.pump(tester);
    await tester.ensureVisible(_card('A'));
    await settle(tester);
    expect(_inCard('A', find.byType(TagChip)), findsNWidgets(3));
    expect(_inCard('A', find.text('+2')), findsOneWidget);
    expectNoClippedText(tester, within: _card('A'));
  });

  testWidgets('S01: no sets shows the empty state; its button opens the new '
      'set form', (tester) async {
    setPhone(tester);
    final h = _Harness();
    await h.pump(tester);

    expect(find.text('Chưa có bộ đề nào'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsNothing);
    await tester.tap(find.text('Tạo bộ đề đầu tiên'));
    await settle(tester);
    expect(find.text('Bộ đề mới'), findsOneWidget);
    expect(find.text('Lưu và soạn câu hỏi'), findsOneWidget);
  });

  testWidgets('S02: cards show subject, grade, status, progress and last '
      'edit; last edited first', (tester) async {
    setPhone(tester);
    final h = _Harness();
    await h.shuffled('Kiểm tra 15 phút – Chương 1');
    await h.draft('Kiểm tra giữa kỳ I', written: 32);
    await h.pump(tester);

    expect(_cardTitles(tester), [
      'Kiểm tra giữa kỳ I',
      'Kiểm tra 15 phút – Chương 1',
    ]);
    const draft = 'Kiểm tra giữa kỳ I';
    expect(_inCard(draft, find.text('Vật lý · Lớp 11')), findsOneWidget);
    expect(_inCard(draft, find.text('Nháp')), findsOneWidget);
    expect(_inCard(draft, find.text('32/40 câu')), findsOneWidget);
    expect(_inCard(draft, find.text('Sửa 2 giờ trước')), findsOneWidget);
    final progress = tester.widget<LinearProgressIndicator>(
      _inCard(draft, find.byType(LinearProgressIndicator)),
    );
    expect(progress.value, closeTo(0.8, 1e-9));

    const done = 'Kiểm tra 15 phút – Chương 1';
    expect(_inCard(done, find.text('Toán · Lớp 10')), findsOneWidget);
    expect(_inCard(done, find.text('Đã trộn 2 mã')), findsOneWidget);
    expect(_inCard(done, find.text('2/2 câu')), findsOneWidget);
    expect(
      _inCard(done, find.text('3 bài đã chấm · sửa hôm qua')),
      findsOneWidget,
    );

    expect(find.text('Tất cả 2'), findsOneWidget);
    expect(find.text('Nháp 1'), findsOneWidget);
    expect(find.text('Đã trộn 1'), findsOneWidget);
    expect(find.widgetWithText(FloatingActionButton, 'Bộ đề mới'), findsOne);

    await tester.tap(find.text(draft));
    await settle(tester);
    expect(find.textContaining(RegExp(r'^Câu hỏi \d')), findsOneWidget);
  });

  testWidgets('US-09-AC1 the list follows changes made elsewhere', (
    tester,
  ) async {
    setPhone(tester);
    final h = _Harness();
    final set = await h.draft('Đề nháp', written: 1);
    await h.pump(tester);
    expect(_inCard('Đề nháp', find.text('1/40 câu')), findsOneWidget);

    // Another screen (the editor) adds a question.
    await h.examSets.addQuestion(set.id, content: 'Câu', options: _options);
    await settle(tester);
    expect(_inCard('Đề nháp', find.text('2/40 câu')), findsOneWidget);

    // The shuffle screen stores variants.
    await h.variants.addVariants(set.id, [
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
    await settle(tester);
    expect(_inCard('Đề nháp', find.text('Đã trộn 1 mã')), findsOneWidget);
    expect(
      _inCard('Đề nháp', find.text('Chưa chấm bài nào · sửa vừa xong')),
      findsOneWidget,
    );

    // A set created and renamed elsewhere comes first.
    h.clock = _now.subtract(const Duration(seconds: 1));
    await h.examSets.addQuestion(set.id, content: 'Câu', options: _options);
    h.clock = _now;
    final other = await h.examSets.createExamSet(title: 'Đề mới tạo');
    await settle(tester);
    expect(_cardTitles(tester), ['Đề mới tạo', 'Đề nháp']);
    h.clock = _now.add(const Duration(seconds: 1));
    await h.examSets.updateExamSet(other.copyWith(title: 'Đề đổi tên'));
    await settle(tester);
    expect(_cardTitles(tester), ['Đề đổi tên', 'Đề nháp']);

    await h.examSets.deleteExamSet(other.id);
    await settle(tester);
    expect(_cardTitles(tester), ['Đề nháp']);
  });

  testWidgets('search by name ignores case and tone marks; chips filter by '
      'status', (tester) async {
    setPhone(tester);
    final h = _Harness();
    await h.shuffled('Kiểm tra 15 phút – Chương 1');
    await h.draft('Kiểm tra 15 phút – Chương 2');
    await h.draft('Ôn tập chương 3');
    await h.pump(tester);
    expect(find.byType(ExamSetCard), findsNWidgets(3));

    await tester.enterText(find.byType(TextField), '15 phút');
    await settle(tester);
    expect(_cardTitles(tester).toSet(), {
      'Kiểm tra 15 phút – Chương 1',
      'Kiểm tra 15 phút – Chương 2',
    });

    await tester.enterText(find.byType(TextField), '15 PHUT');
    await settle(tester);
    expect(find.byType(ExamSetCard), findsNWidgets(2));

    await tester.tap(find.text('Đã trộn 1'));
    await settle(tester);
    expect(_cardTitles(tester), ['Kiểm tra 15 phút – Chương 1']);

    await tester.enterText(find.byType(TextField), 'không có');
    await settle(tester);
    expect(find.byType(ExamSetCard), findsNothing);
    expect(find.text('Không tìm thấy bộ đề'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close));
    await settle(tester);
    await tester.tap(find.text('Tất cả 3'));
    await settle(tester);
    expect(find.byType(ExamSetCard), findsNWidgets(3));
  });

  testWidgets('duplicate adds "(bản sao)" as a draft with the questions but '
      'no variants or graded sheets', (tester) async {
    setPhone(tester);
    final h = _Harness();
    await h.shuffled('Giữa kỳ I');
    await h.pump(tester);

    await _pickAction(tester, 'Giữa kỳ I', 'Nhân bản');
    expect(find.text('Đã tạo bản sao'), findsOneWidget);
    expect(_cardTitles(tester), ['Giữa kỳ I (bản sao)', 'Giữa kỳ I']);
    const copy = 'Giữa kỳ I (bản sao)';
    expect(_inCard(copy, find.text('Nháp')), findsOneWidget);
    expect(_inCard(copy, find.text('2/2 câu')), findsOneWidget);
    expect(_inCard(copy, find.text('Sửa vừa xong')), findsOneWidget);
    expect(await h.counts(), {
      'exam_set': 2,
      'question': 4,
      'option': 16,
      'variant': 2,
      'submission': 3,
    });
    // The snackbar is still up: the action sheet opens above it.
    expect(find.text('Đã tạo bản sao'), findsOneWidget);
    await _pickAction(tester, copy, 'Xoá bộ đề');
    expect(find.text('Xoá bộ đề?'), findsOneWidget);
  });

  testWidgets('US-09-AC2 delete asks first, then undo restores the set with '
      'its variants and graded sheets', (tester) async {
    setPhone(tester);
    final h = _Harness();
    await h.shuffled('Giữa kỳ I');
    await h.draft('Giữ lại');
    await h.pump(tester);
    final before = await h.counts();

    await _pickAction(tester, 'Giữa kỳ I', 'Xoá bộ đề');
    expect(find.text('Xoá bộ đề?'), findsOneWidget);
    expect(
      find.text(
        'Xoá “Giữa kỳ I” cùng 2 mã đề và 3 bài đã chấm. '
        'Bạn có 5 giây để hoàn tác.',
      ),
      findsOneWidget,
    );

    // Cancel keeps it.
    await tester.tap(find.text('Huỷ'));
    await settle(tester);
    expect(find.text('Giữa kỳ I'), findsOneWidget);

    await _pickAction(tester, 'Giữa kỳ I', 'Xoá bộ đề');
    await tester.tap(find.widgetWithText(FilledButton, 'Xoá'));
    await settle(tester);
    expect(find.text('Giữa kỳ I'), findsNothing);
    expect(find.text('Đã xoá bộ đề'), findsOneWidget);
    expect((await h.counts())['submission'], 0);

    await tester.tap(find.text('Hoàn tác'));
    await settle(tester);
    // US-12-AC3: an undone delete keeps the pictures.
    await tester.pump(const Duration(seconds: 5));
    await settle(tester);
    expect(h.images.deleted, isEmpty);
    expect(_cardTitles(tester), ['Giữ lại', 'Giữa kỳ I']);
    expect(_inCard('Giữa kỳ I', find.text('Đã trộn 2 mã')), findsOneWidget);
    expect(
      _inCard('Giữa kỳ I', find.text('3 bài đã chấm · sửa hôm qua')),
      findsOneWidget,
    );
    expect(await h.counts(), before);
  });

  testWidgets('a draft delete names no variants; after 5 s the undo is gone '
      'and US-12-AC3 its pictures are deleted', (tester) async {
    setPhone(tester);
    final h = _Harness();
    final set = await h.draft('Nháp');
    await h.examSets.addQuestion(
      set.id,
      content: 'Cho hình vẽ',
      imagePath: '$questionImagesFolder/q.jpg',
      options: [
        const OptionDraft(content: 'A', isCorrect: true),
        const OptionDraft(
          content: 'B',
          imagePath: '$questionImagesFolder/b.jpg',
        ),
        const OptionDraft(content: 'C'),
        const OptionDraft(content: 'D'),
      ],
    );
    await h.pump(tester);

    await _pickAction(tester, 'Nháp', 'Xoá bộ đề');
    expect(find.text('Xoá “Nháp”. Bạn có 5 giây để hoàn tác.'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Xoá'));
    await settle(tester);
    expect(find.text('Hoàn tác'), findsOneWidget);
    // Undo still possible: the pictures stay.
    expect(h.images.deleted, isEmpty);

    await tester.pump(const Duration(seconds: 5));
    await settle(tester);
    expect(find.text('Hoàn tác'), findsNothing);
    // US-12-AC3: the undo window closed, the set's pictures go.
    expect(
      h.images.deleted,
      unorderedEquals([
        '$questionImagesFolder/q.jpg',
        '$questionImagesFolder/b.jpg',
      ]),
    );
    expect(find.text('Chưa có bộ đề nào'), findsOneWidget);
    expect((await h.counts())['exam_set'], 0);
  });

  testWidgets('US-09-AC3 200 sets: only visible cards are built and the list '
      'scrolls to the last one', (tester) async {
    setPhone(tester);
    final h = _Harness();
    await h.db.transaction(() async {
      for (var i = 0; i < 200; i++) {
        h.clock = _now.subtract(Duration(minutes: i));
        await h.examSets.createExamSet(
          title: 'Bộ đề số ${i + 1}',
          subject: 'Toán',
          grade: 10 + i % 3,
          questionCount: 40,
        );
      }
    });
    await h.pump(tester);

    expect(find.text('Tất cả 200'), findsOneWidget);
    final built = tester.widgetList(find.byType(ExamSetCard)).length;
    expect(built, lessThan(15));

    await tester.scrollUntilVisible(
      find.text('Bộ đề số 200'),
      2000,
      scrollable: find.byType(Scrollable).first,
    );
    await settle(tester);
    expect(find.text('Bộ đề số 200'), findsOneWidget);
    expect(find.text('Bộ đề số 1'), findsNothing);
    expect(tester.widgetList(find.byType(ExamSetCard)).length, lessThan(15));
    expect(tester.takeException(), isNull);
  });

  testWidgets('long titles at text scale 2.0 on a 320 dp screen are not cut', (
    tester,
  ) async {
    setPhone(tester, logicalSize: const Size(320, 640), textScale: 2);
    final h = _Harness();
    await h.shuffled(
      'Kiểm tra cuối học kỳ I năm học 2026–2027 – Toán 10 – Đề chính thức số 1',
    );
    await h.pump(tester);
    expect(find.byType(ExamSetCard), findsOneWidget);
    expectNoClippedText(tester);
    expect(tester.takeException(), isNull);
  });
}
