import 'dart:math' as math;

import 'package:bode1001/app/app.dart';
import 'package:bode1001/app/router.dart';
import 'package:bode1001/core/images/illustration_codec.dart';
import 'package:bode1001/core/images/illustration_cropper.dart';
import 'package:bode1001/core/images/illustration_picker.dart';
import 'package:bode1001/data/database.dart';
import 'package:bode1001/data/providers.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

/// Hands the editor a large noisy photo instead of opening the gallery.
class _PhotoPicker implements IllustrationPicker {
  _PhotoPicker(this.bytes);

  final Uint8List bytes;

  @override
  Future<IllustrationPick> pick(IllustrationSource source) async =>
      IllustrationPicked(bytes);

  @override
  Future<void> openSettings() async {}
}

/// Stands in for the native crop screen (uCrop cannot be tapped from a
/// Flutter test): keeps the left half of the picture, as "Xong" would.
class _HalfCropper implements IllustrationCropper {
  final opened = <IllustrationCropStyle>[];

  @override
  Future<Uint8List?> crop(Uint8List bytes, IllustrationCropStyle style) async {
    opened.add(style);
    final image = img.decodeImage(bytes)!;
    final half = img.copyCrop(
      image,
      x: 0,
      y: 0,
      width: image.width ~/ 2,
      height: image.height,
    );
    return img.encodePng(half, level: 1);
  }
}

Uint8List _bigPhoto() {
  final random = math.Random(7);
  final image = img.Image(width: 2400, height: 1800);
  for (final p in image) {
    p
      ..r = random.nextInt(256)
      ..g = random.nextInt(256)
      ..b = random.nextInt(256);
  }
  return img.encodePng(image, level: 1);
}

ProviderContainer _container(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(BodeApp)));

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Waits for real work (isolate compression, file writes, autosave).
Future<void> _waitFor(WidgetTester tester, bool Function() done) async {
  for (var i = 0; i < 200 && !done(); i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  await tester.pumpAndSettle();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('US-12: a picked photo is stored compressed in the app folder; '
      'its file goes with the question and with the set', (tester) async {
    final photo = _bigPhoto();
    final cropper = _HalfCropper();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWith((ref) {
            final db = AppDatabase(
              DatabaseConnection(
                NativeDatabase.memory(),
                closeStreamsSynchronously: true,
              ),
            );
            ref.onDispose(db.close);
            return db;
          }),
          illustrationPickerProvider.overrideWithValue(_PhotoPicker(photo)),
          illustrationCropperProvider.overrideWithValue(cropper),
        ],
        child: const BodeApp(),
      ),
    );
    await tester.pumpAndSettle();
    final container = _container(tester);
    final repo = container.read(examSetRepositoryProvider);
    final store = container.read(questionImageStoreProvider);
    final set = await repo.createExamSet(
      title: 'Ảnh minh hoạ',
      questionCount: 3,
    );

    container.read(appRouterProvider).push(AppRoutes.questionEditor(set.id));
    await tester.pumpAndSettle();
    await _tap(tester, find.byKey(const Key('questionAddImage')));
    await _tap(tester, find.text('Chọn từ thư viện'));
    await _waitFor(
      tester,
      () => find.byKey(const Key('questionImage')).evaluate().isNotEmpty,
    );
    expect(find.byKey(const Key('questionImage')), findsOneWidget);

    await _tap(tester, find.byKey(const Key('questionOptionAddImage1')));
    await _tap(tester, find.text('Chọn từ thư viện'));
    await _waitFor(
      tester,
      () => find.byKey(const Key('questionOptionImage1')).evaluate().isNotEmpty,
    );

    // Autosave.
    String? questionPath;
    String? optionPath;
    for (var i = 0; i < 50 && optionPath == null; i++) {
      await tester.pump(const Duration(milliseconds: 200));
      final stored = await repo.getQuestions(set.id);
      if (stored.isEmpty) continue;
      questionPath = stored.single.question.imagePath;
      optionPath = stored.single.options[1].imagePath;
    }
    expect(questionPath, isNotNull);
    expect(optionPath, isNotNull);

    // US-12-AC1: compressed to at most 500 KB, long edge at most 1600 px.
    for (final path in [questionPath!, optionPath!]) {
      final file = await store.resolve(path);
      expect(await file.exists(), isTrue);
      final bytes = await file.readAsBytes();
      expect(bytes.length, lessThanOrEqualTo(maxIllustrationBytes));
      final stored = img.decodeJpg(bytes)!;
      expect(math.max(stored.width, stored.height), lessThanOrEqualTo(1600));
      // The cropped picture (1200 × 1800) is what is stored.
      expect(stored.width / stored.height, closeTo(1200 / 1800, 0.01));
    }
    expect(cropper.opened, hasLength(2));
    expect(cropper.opened.first.title, 'Cắt ảnh');

    // Leave the editor before deleting under it.
    container.read(appRouterProvider).pop();
    await tester.pumpAndSettle();

    // US-12-AC3: deleting the question deletes both files.
    final question = (await repo.getQuestions(set.id)).single.question;
    await repo.deleteQuestion(question.id);
    expect(await (await store.resolve(questionPath)).exists(), isFalse);
    expect(await (await store.resolve(optionPath)).exists(), isFalse);

    // US-12-AC3: deleting the set deletes its files once undo is over.
    final again = await store.importImage(photo);
    await repo.addQuestion(
      set.id,
      content: 'Cho hình vẽ',
      imagePath: again,
      options: const [],
    );
    final deleted = await repo.deleteExamSet(set.id);
    expect(await (await store.resolve(again)).exists(), isTrue);
    await repo.discardDeleted(deleted!);
    expect(await (await store.resolve(again)).exists(), isFalse);
  });
}
