import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:bode1001/app/app.dart';
import 'package:bode1001/app/router.dart';
import 'package:bode1001/data/providers.dart';
import 'package:bode1001/data/question_images.dart';
import 'package:bode1001/data/repositories/exam_set_repository.dart';
import 'package:bode1001/domain/paste_parser.dart';
import 'package:bode1001/features/word_import/word_import_service.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';

import '../../support/docx_fixture.dart';
import '../../support/layout_checks.dart';
import '../../support/test_database.dart';

class _TrackedImporter extends WordImportService {
  _TrackedImporter(super.images);
  Completer<void> done = Zone.root.run(() => Completer<void>());
  Object? error;
  @override
  Future<List<PastedQuestion>> read(XFile file) => Zone.root.run(() async {
    try {
      return await super.read(file);
    } catch (e) {
      error = e;
      rethrow;
    } finally {
      done.complete();
    }
  });
}

Future<void> _waitImport(WidgetTester tester, _TrackedImporter importer) async {
  await runDb(tester, () async {
    await importer.done.future;
    // Let the caller of read() update the preview on the real event loop.
    await Future<void>.delayed(Duration.zero);
  });
  await settle(tester);
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await settle(tester);
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets(
    'Word journey: fix answer, keep embedded pictures, save in source order',
    (tester) async {
      setPhone(tester);
      final db = openTestDatabase();
      addTearDown(() async {
        await tester.pumpWidget(const SizedBox.shrink());
        await runDb(tester, db.close);
      });
      final dir = Directory.systemTemp.createTempSync('word-widget-');
      addTearDown(() => dir.deleteSync(recursive: true));
      final store = QuestionImageStore(db, baseDirectory: () async => dir);
      final importer = _TrackedImporter(store);
      final png = img.encodePng(
        img.Image(width: 12, height: 8)..clear(img.ColorRgb8(255, 0, 0)),
      );
      const picture =
          '<w:r><w:drawing><a:blip r:embed="rId1"/></w:drawing></w:r>';
      final body =
          wordQuestion(correct: 1, properties: '<w:u/>')
              .replaceFirst(
                'Nội dung 1</w:t></w:r>',
                'Nội dung 1</w:t></w:r>$picture',
              )
              .replaceFirst(
                'Lựa chọn 2</w:t></w:r>',
                'Lựa chọn 2</w:t></w:r>$picture',
              ) +
          wordQuestion(number: 2);
      final bytes = docxFixture(
        body,
        parts: {
          'word/_rels/document.xml.rels': utf8.encode(
            '<Relationships><Relationship Id="rId1" Target="media/one.png"/></Relationships>',
          ),
          'word/media/one.png': png,
        },
      );
      final repo = ExamSetRepository(db);
      final set = await runDb(
        tester,
        () => repo.createExamSet(title: 'Nhập Word', questionCount: 10),
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            questionImageStoreProvider.overrideWithValue(store),
            wordImportServiceProvider.overrideWithValue(importer),
            wordFilePickerProvider.overrideWithValue(
              () async => XFile.fromData(bytes, path: 'de.docx'),
            ),
          ],
          child: const BodeApp(),
        ),
      );
      await settle(tester);
      final router = ProviderScope.containerOf(
        tester.element(find.byType(BodeApp)),
      ).read(appRouterProvider);
      router.push(AppRoutes.examSetQuestions(set.id));
      await settle(tester);
      await _tap(tester, find.byTooltip('Thêm thao tác'));
      await _tap(tester, find.text('Nhập từ file Word'));
      await _waitImport(tester, importer);
      expect(importer.error, isNull);
      expect(find.text('Tìm thấy 2 câu'), findsOneWidget);
      expect(find.text('Chưa có đáp án đúng'), findsOneWidget);
      await _tap(tester, find.byKey(const Key('pasteCorrect1_3')));
      expect(find.text('Chưa có đáp án đúng'), findsNothing);
      await _tap(tester, find.byKey(const Key('pasteAdd')));
      final saved = await runDb(tester, () => repo.getQuestions(set.id));
      expect(saved.map((q) => q.question.content), [
        'Nội dung 1',
        'Nội dung 2',
      ]);
      expect(saved[0].options.singleWhere((o) => o.isCorrect).originalIndex, 1);
      expect(saved[1].options.singleWhere((o) => o.isCorrect).originalIndex, 3);
      final questionImage = saved[0].question.imagePath;
      final optionImage = saved[0].options[2].imagePath;
      expect(questionImage, isNotNull);
      expect(optionImage, questionImage);
      expect(File('${dir.path}/$questionImage').existsSync(), isTrue);
    },
  );

  testWidgets('wrong type, empty document and retry are clear at large text', (
    tester,
  ) async {
    setPhone(
      tester,
      logicalSize: const Size(320, 844),
      textScale: 2,
      brightness: Brightness.dark,
    );
    final db = openTestDatabase();
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      await runDb(tester, db.close);
    });
    final importer = _TrackedImporter(QuestionImageStore(db));
    var file = XFile.fromData(Uint8List.fromList([1, 2]), path: 'de.doc');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          wordImportServiceProvider.overrideWithValue(importer),
          wordFilePickerProvider.overrideWithValue(() async => file),
        ],
        child: const BodeApp(),
      ),
    );
    await settle(tester);
    ProviderScope.containerOf(tester.element(find.byType(BodeApp)))
        .read(appRouterProvider)
        .push(AppRoutes.wordQuestions('missing'));
    await settle(tester);
    await _waitImport(tester, importer);
    expect(
      find.textContaining('File không phải tài liệu Word .docx'),
      findsOneWidget,
    );
    expectNoClippedText(tester);
    file = XFile.fromData(
      docxFixture(wordParagraph('Đề chưa có câu hỏi')),
      path: 'de.docx',
    );
    importer.done = Zone.root.run(() => Completer<void>());
    await _tap(tester, find.byKey(const Key('wordChoose')));
    await _waitImport(tester, importer);
    expect(find.textContaining('Không tìm thấy câu hỏi'), findsOneWidget);
    expect(tester.takeException(), isNull);
    expectNoClippedText(tester);
  });

  testWidgets('Equation stays excluded after fixing the correct answer', (
    tester,
  ) async {
    setPhone(tester);
    final db = openTestDatabase();
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      await runDb(tester, db.close);
    });
    final importer = _TrackedImporter(QuestionImageStore(db));
    final body = wordQuestion().replaceFirst(
      '</w:p>',
      '<m:oMath><m:r><m:t>x</m:t></m:r></m:oMath></w:p>',
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          wordImportServiceProvider.overrideWithValue(importer),
          wordFilePickerProvider.overrideWithValue(
            () async => XFile.fromData(docxFixture(body), path: 'de.docx'),
          ),
        ],
        child: const BodeApp(),
      ),
    );
    await settle(tester);
    ProviderScope.containerOf(tester.element(find.byType(BodeApp)))
        .read(appRouterProvider)
        .push(AppRoutes.wordQuestions('missing'));
    await settle(tester);
    await _waitImport(tester, importer);
    expect(importer.error, isNull);
    await _tap(tester, find.byKey(const Key('pasteCorrect0_0')));
    expect(find.textContaining('Chứa công thức Equation'), findsOneWidget);
    expect(find.text('Thêm 0 câu hợp lệ'), findsOneWidget);
  });
}
