import 'dart:io';
import 'dart:typed_data';

import 'package:bode1001/app/app.dart';
import 'package:bode1001/app/router.dart';
import 'package:bode1001/core/images/illustration_cropper.dart';
import 'package:bode1001/core/images/illustration_picker.dart';
import 'package:bode1001/data/database.dart';
import 'package:bode1001/data/providers.dart';
import 'package:bode1001/data/question_images.dart';
import 'package:bode1001/data/repositories/exam_set_repository.dart';
import 'package:bode1001/domain/exam_set.dart';
import 'package:bode1001/domain/question.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/layout_checks.dart';
import '../../support/test_database.dart';

/// Camera and library stand-in: answers with [results] and counts calls.
class _FakePicker implements IllustrationPicker {
  final results = <IllustrationSource, IllustrationPick>{
    IllustrationSource.camera: IllustrationPicked(Uint8List(4)),
    IllustrationSource.gallery: IllustrationPicked(Uint8List(4)),
  };
  final picked = <IllustrationSource>[];
  var settingsOpened = 0;

  @override
  Future<IllustrationPick> pick(IllustrationSource source) async {
    picked.add(source);
    return results[source]!;
  }

  @override
  Future<void> openSettings() async => settingsOpened++;
}

/// Crop screen stand-in: returns [result] ("Xong") or null (cancelled).
class _FakeCropper implements IllustrationCropper {
  Uint8List? Function(Uint8List bytes) result = (bytes) =>
      Uint8List.fromList([...bytes, 9]);
  final opened = <Uint8List>[];
  final styles = <IllustrationCropStyle>[];

  @override
  Future<Uint8List?> crop(Uint8List bytes, IllustrationCropStyle style) async {
    opened.add(bytes);
    styles.add(style);
    return result(bytes);
  }
}

/// File store without disk I/O (which never finishes on the fake clock).
class _FakeStore implements QuestionImageStore {
  var _next = 0;
  final deleted = <String>[];
  final imported = <Uint8List>[];

  @override
  Future<String> importImage(Uint8List bytes) async {
    imported.add(bytes);
    return '$questionImagesFolder/picture${_next++}.jpg';
  }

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
    repo = ExamSetRepository(db);
  }

  final AppDatabase db;
  late final ExamSetRepository repo;
  final picker = _FakePicker();
  final cropper = _FakeCropper();
  final store = _FakeStore();

  Future<void> open(WidgetTester tester, String examSetId) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          illustrationPickerProvider.overrideWithValue(picker),
          illustrationCropperProvider.overrideWithValue(cropper),
          questionImageStoreProvider.overrideWithValue(store),
        ],
        child: const BodeApp(),
      ),
    );
    await settle(tester);
    ProviderScope.containerOf(tester.element(find.byType(BodeApp)))
        .read(appRouterProvider)
        .push(AppRoutes.questionEditor(examSetId));
    await settle(tester);
  }

  Future<List<QuestionWithOptions>> questions(
    WidgetTester tester,
    String examSetId,
  ) async => (await tester.runAsync(() => repo.getQuestions(examSetId)))!;
}

Future<void> _tapKey(WidgetTester tester, String key) async {
  await tester.ensureVisible(find.byKey(Key(key)));
  await tester.tap(find.byKey(Key(key)));
  await settle(tester);
}

Future<void> _tapText(WidgetTester tester, String text) async {
  await tester.tap(find.text(text));
  await settle(tester);
}

/// Waits for the autosave (500 ms after the last change).
Future<void> _saved(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 600));
  await settle(tester);
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('journey 1–2: a library picture goes under the question and '
      'is saved as a path', (tester) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.repo.createExamSet(title: 'Đề', questionCount: 5);
    await h.open(tester, set.id);

    await _tapKey(tester, 'questionAddImage');
    expect(find.text('Ảnh minh hoạ'), findsOneWidget);
    expect(find.text('Chụp ảnh'), findsOneWidget);
    expect(find.text('Chọn từ thư viện'), findsOneWidget);
    // Nothing to remove yet.
    expect(find.text('Xoá ảnh'), findsNothing);
    await _tapText(tester, 'Chọn từ thư viện');

    expect(h.picker.picked, [IllustrationSource.gallery]);
    expect(find.byKey(const Key('questionImage')), findsOneWidget);
    expect(find.byKey(const Key('questionAddImage')), findsNothing);
    await _saved(tester);
    final [stored] = await h.questions(tester, set.id);
    expect(stored.question.imagePath, '$questionImagesFolder/picture0.jpg');
  });

  testWidgets('US-12-AC2 the camera is asked for only when "Chụp ảnh" is '
      'chosen', (tester) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.repo.createExamSet(title: 'Đề', questionCount: 5);
    await h.open(tester, set.id);
    expect(h.picker.picked, isEmpty);

    await _tapKey(tester, 'questionAddImage');
    expect(h.picker.picked, isEmpty, reason: 'the sheet asks nothing yet');
    await _tapText(tester, 'Chụp ảnh');

    expect(h.picker.picked, [IllustrationSource.camera]);
  });

  testWidgets('US-12-AC2 a refused camera explains how to allow it in '
      'Settings', (tester) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    h.picker.results[IllustrationSource.camera] =
        const IllustrationAccessDenied(IllustrationSource.camera);
    final set = await h.repo.createExamSet(title: 'Đề', questionCount: 5);
    await h.open(tester, set.id);

    await _tapKey(tester, 'questionAddImage');
    await _tapText(tester, 'Chụp ảnh');

    expect(find.text('Chưa được dùng camera'), findsOneWidget);
    expect(find.textContaining('mở Cài đặt'), findsOneWidget);
    await _tapText(tester, 'Mở Cài đặt');
    expect(h.picker.settingsOpened, 1);
    expect(find.byKey(const Key('questionImage')), findsNothing);

    // "Để sau" just closes.
    await _tapKey(tester, 'questionAddImage');
    await _tapText(tester, 'Chụp ảnh');
    await _tapText(tester, 'Để sau');
    expect(find.text('Chưa được dùng camera'), findsNothing);
    expect(h.picker.settingsOpened, 1);
  });

  testWidgets('US-12-AC2 a refused library explains how to allow it in '
      'Settings', (tester) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    h.picker.results[IllustrationSource.gallery] =
        const IllustrationAccessDenied(IllustrationSource.gallery);
    final set = await h.repo.createExamSet(title: 'Đề', questionCount: 5);
    await h.open(tester, set.id);

    await _tapKey(tester, 'questionAddImage');
    await _tapText(tester, 'Chọn từ thư viện');

    expect(find.text('Chưa được xem thư viện ảnh'), findsOneWidget);
    await _tapText(tester, 'Mở Cài đặt');
    expect(h.picker.settingsOpened, 1);
  });

  testWidgets('cancelling the camera changes nothing', (tester) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    h.picker.results[IllustrationSource.camera] = const IllustrationCancelled();
    final set = await h.repo.createExamSet(title: 'Đề', questionCount: 5);
    await h.open(tester, set.id);

    await _tapKey(tester, 'questionAddImage');
    await _tapText(tester, 'Chụp ảnh');

    expect(find.byKey(const Key('questionImage')), findsNothing);
    expect(find.text('Đã lưu'), findsNothing);
  });

  testWidgets('journey 4: answer B gets its own picture next to it', (
    tester,
  ) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.repo.createExamSet(title: 'Đề', questionCount: 5);
    await h.open(tester, set.id);

    expect(find.byTooltip('Thêm ảnh cho đáp án B'), findsOneWidget);
    await _tapKey(tester, 'questionOptionAddImage1');
    await _tapText(tester, 'Chọn từ thư viện');

    expect(find.byKey(const Key('questionOptionImage1')), findsOneWidget);
    expect(find.byKey(const Key('questionOptionAddImage1')), findsNothing);
    expect(find.bySemanticsLabel('Ảnh minh hoạ đáp án B'), findsOneWidget);
    await _saved(tester);
    final [stored] = await h.questions(tester, set.id);
    expect(stored.question.imagePath, isNull);
    expect(
      [for (final o in stored.options) o.imagePath],
      [null, '$questionImagesFolder/picture0.jpg', null, null],
    );
  });

  testWidgets('journey 3 + US-12-AC3: full screen, replace, then remove; '
      'each old file is deleted after the save', (tester) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.repo.createExamSet(title: 'Đề', questionCount: 5);
    await h.open(tester, set.id);
    await _tapKey(tester, 'questionAddImage');
    await _tapText(tester, 'Chọn từ thư viện');
    await _saved(tester);

    await _tapKey(tester, 'questionImage');
    expect(find.text('Ảnh minh hoạ câu hỏi'), findsOneWidget);
    expect(find.text('Thay ảnh'), findsOneWidget);
    expect(find.text('Xoá ảnh'), findsOneWidget);
    await _tapKey(tester, 'illustrationViewerReplace');
    await _tapText(tester, 'Chụp ảnh');
    await _saved(tester);

    var [stored] = await h.questions(tester, set.id);
    expect(stored.question.imagePath, '$questionImagesFolder/picture1.jpg');
    expect(h.store.deleted, contains('$questionImagesFolder/picture0.jpg'));

    await _tapKey(tester, 'questionImage');
    await _tapKey(tester, 'illustrationViewerRemove');
    expect(find.byKey(const Key('questionImage')), findsNothing);
    expect(find.byKey(const Key('questionAddImage')), findsOneWidget);
    await _saved(tester);

    [stored] = await h.questions(tester, set.id);
    expect(stored.question.imagePath, isNull);
    expect(h.store.deleted, contains('$questionImagesFolder/picture1.jpg'));
  });

  testWidgets('a locked set shows pictures but cannot change them', (
    tester,
  ) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.repo.createExamSet(title: 'Đề', questionCount: 5);
    await h.repo.addQuestion(
      set.id,
      content: 'Cho hình vẽ',
      imagePath: '$questionImagesFolder/q.jpg',
      options: const [
        OptionDraft(content: '1', isCorrect: true),
        OptionDraft(content: '2'),
        OptionDraft(content: '3'),
        OptionDraft(content: '4'),
      ],
    );
    await h.repo.updateExamSet(set.copyWith(status: ExamSetStatus.locked));
    await h.open(tester, set.id);

    expect(find.byKey(const Key('questionImage')), findsOneWidget);
    expect(find.byKey(const Key('questionOptionAddImage0')), findsNothing);
    await _tapKey(tester, 'questionImage');
    expect(find.text('Thay ảnh'), findsNothing);
    expect(find.text('Xoá ảnh'), findsNothing);
    expect(h.cropper.opened, isEmpty);
  });

  testWidgets('S2-1-AC1 a picked picture opens the crop screen and "Xong" '
      'stores the cropped picture through the compressor', (tester) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    h.picker.results[IllustrationSource.gallery] = IllustrationPicked(
      Uint8List.fromList([1, 2, 3]),
    );
    final set = await h.repo.createExamSet(title: 'Đề', questionCount: 5);
    await h.open(tester, set.id);

    await _tapKey(tester, 'questionAddImage');
    await _tapText(tester, 'Chọn từ thư viện');

    expect(h.cropper.opened, [
      [1, 2, 3],
    ]);
    expect(h.store.imported, [
      [1, 2, 3, 9],
    ]);
    expect(find.byKey(const Key('questionImage')), findsOneWidget);
  });

  testWidgets('S2-1-AC1 cancelling the crop keeps the old picture and stores '
      'nothing', (tester) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.repo.createExamSet(title: 'Đề', questionCount: 5);
    await h.open(tester, set.id);
    await _tapKey(tester, 'questionAddImage');
    await _tapText(tester, 'Chọn từ thư viện');
    await _saved(tester);

    h.cropper.result = (_) => null;
    await _tapKey(tester, 'questionImage');
    await _tapKey(tester, 'illustrationViewerReplace');
    await _tapText(tester, 'Chụp ảnh');
    await _saved(tester);

    expect(h.cropper.opened, hasLength(2));
    expect(h.store.imported, hasLength(1));
    expect(h.store.deleted, isEmpty);
    final [stored] = await h.questions(tester, set.id);
    expect(stored.question.imagePath, '$questionImagesFolder/picture0.jpg');
  });

  testWidgets('S2-1-AC1 cancelling the crop of a new picture adds none', (
    tester,
  ) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    h.cropper.result = (_) => null;
    final set = await h.repo.createExamSet(title: 'Đề', questionCount: 5);
    await h.open(tester, set.id);

    await _tapKey(tester, 'questionOptionAddImage1');
    await _tapText(tester, 'Chọn từ thư viện');

    expect(h.cropper.opened, hasLength(1));
    expect(h.store.imported, isEmpty);
    expect(find.byKey(const Key('questionOptionImage1')), findsNothing);
    expect(find.byKey(const Key('questionOptionAddImage1')), findsOneWidget);
  });

  testWidgets(
    'S2-1-AC2 "Thay ảnh" in the viewer goes through the crop screen',
    (tester) async {
      setPhone(tester);
      final h = _Harness();
      addTearDown(h.db.close);
      final set = await h.repo.createExamSet(title: 'Đề', questionCount: 5);
      await h.open(tester, set.id);
      await _tapKey(tester, 'questionOptionAddImage2');
      await _tapText(tester, 'Chọn từ thư viện');

      await _tapKey(tester, 'questionOptionImage2');
      await _tapKey(tester, 'illustrationViewerReplace');
      await _tapText(tester, 'Chụp ảnh');
      await _saved(tester);

      expect(h.picker.picked, [
        IllustrationSource.gallery,
        IllustrationSource.camera,
      ]);
      expect(h.cropper.opened, hasLength(2));
      final [stored] = await h.questions(tester, set.id);
      expect(stored.options[2].imagePath, '$questionImagesFolder/picture1.jpg');
    },
  );

  testWidgets('S2-1-AC3 the crop screen gets Vietnamese labels from l10n and '
      'the theme colours', (tester) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.repo.createExamSet(title: 'Đề', questionCount: 5);
    await h.open(tester, set.id);

    await _tapKey(tester, 'questionAddImage');
    await _tapText(tester, 'Chọn từ thư viện');

    final [style] = h.cropper.styles;
    expect(style.title, 'Cắt ảnh');
    expect(style.doneLabel, 'Xong');
    expect(style.cancelLabel, 'Huỷ');
    final colors = Theme.of(
      tester.element(find.byKey(const Key('questionImage'))),
    ).colorScheme;
    expect(style.colors, colors);
  });

  testWidgets('pictures fit a narrow phone with the largest text', (
    tester,
  ) async {
    setPhone(tester, logicalSize: const Size(320, 640), textScale: 2);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.repo.createExamSet(title: 'Đề', questionCount: 5);
    await h.open(tester, set.id);
    await _tapKey(tester, 'questionOptionAddImage1');
    await _tapText(tester, 'Chọn từ thư viện');
    await _tapKey(tester, 'questionCorrect1');

    expect(tester.takeException(), isNull);
  });
}
