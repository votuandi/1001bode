import 'dart:convert';
import 'dart:io';

import 'package:bode1001/app/app.dart';
import 'package:bode1001/app/router.dart';
import 'package:bode1001/data/providers.dart';
import 'package:bode1001/data/database.dart';
import 'package:bode1001/features/word_import/word_import_service.dart';
import 'package:file_selector/file_selector.dart';
import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test/support/docx_fixture.dart';
import 'common/app.dart';

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'US-38: import local DOCX, correct answer, persist pictures after reopening',
    (tester) async {
      final dir = await Directory.systemTemp.createTemp('word-integration-');
      addTearDown(() => dir.delete(recursive: true));
      final databaseFile = File('${dir.path}/app.sqlite');
      await pumpBodeApp(tester, databaseFile: databaseFile);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(BodeApp)),
      );
      final repo = container.read(examSetRepositoryProvider);
      final set = await repo.createExamSet(title: 'Đề Word', questionCount: 10);
      const drawing =
          '<w:r><w:drawing><a:blip r:embed="rId1"/></w:drawing></w:r>';
      final body =
          wordQuestion(correct: 2, properties: '<w:color w:val="FF0000"/>')
              .replaceFirst(
                'Nội dung 1</w:t></w:r>',
                'Nội dung 1</w:t></w:r>$drawing',
              )
              .replaceFirst(
                'Lựa chọn 1</w:t></w:r>',
                'Lựa chọn 1</w:t></w:r>$drawing',
              ) +
          wordQuestion(number: 2);
      final file = File('${dir.path}/de.docx');
      await file.writeAsBytes(
        docxFixture(
          body,
          parts: {
            'word/_rels/document.xml.rels': utf8.encode(
              '<Relationships><Relationship Id="rId1" Target="media/a.png"/></Relationships>',
            ),
            'word/media/a.png': img.encodePng(
              img.Image(width: 30, height: 20)..clear(img.ColorRgb8(0, 0, 255)),
            ),
          },
        ),
      );
      // Reuse the booted database; only the system picker is substituted. File
      // reads, isolate parsing, native image storage and SQLite remain real.
      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          overrides: [
            appDatabaseProvider.overrideWith((ref) {
              final db = AppDatabase(
                DatabaseConnection(
                  NativeDatabase(databaseFile),
                  closeStreamsSynchronously: true,
                ),
              );
              ref.onDispose(db.close);
              return db;
            }),
            wordFilePickerProvider.overrideWithValue(
              () async => XFile(file.path),
            ),
          ],
          child: const BodeApp(),
        ),
      );
      await tester.pumpAndSettle();
      final current = ProviderScope.containerOf(
        tester.element(find.byType(BodeApp)),
      );
      current.read(appRouterProvider).go(AppRoutes.examSetQuestions(set.id));
      await tester.pumpAndSettle();
      await _tap(tester, find.byTooltip('Thêm thao tác'));
      await _tap(tester, find.text('Nhập từ file Word'));
      expect(find.text('Tìm thấy 2 câu'), findsOneWidget);
      await _tap(tester, find.byKey(const Key('pasteCorrect1_0')));
      await hideKeyboard(tester);
      await _tap(tester, find.byKey(const Key('pasteAdd')));
      final saved = await current
          .read(examSetRepositoryProvider)
          .getQuestions(set.id);
      expect(saved.length, 2);
      expect(saved[0].question.imagePath, isNotNull);
      expect(saved[0].options[1].imagePath, isNotNull);
      expect(saved[1].options.singleWhere((o) => o.isCorrect).originalIndex, 0);
      await pumpBodeApp(tester, databaseFile: databaseFile);
      final reopened = ProviderScope.containerOf(
        tester.element(find.byType(BodeApp)),
      );
      final stored = await reopened
          .read(examSetRepositoryProvider)
          .getQuestions(set.id);
      expect(stored.map((q) => q.question.content), [
        'Nội dung 1',
        'Nội dung 2',
      ]);
      final image = await reopened
          .read(questionImageStoreProvider)
          .resolve(stored[0].options[1].imagePath!);
      expect(await image.exists(), isTrue);
      await image.delete();
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    },
  );
}
