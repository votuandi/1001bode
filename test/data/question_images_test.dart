import 'dart:io';
import 'dart:typed_data';

import 'package:bode1001/core/images/illustration_codec.dart';
import 'package:bode1001/data/database.dart';
import 'package:bode1001/data/question_images.dart';
import 'package:bode1001/data/repositories/exam_set_repository.dart';
import 'package:bode1001/domain/exam_set.dart';
import 'package:bode1001/domain/question.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import '../support/test_database.dart';

/// US-12: illustration files on disk follow the rows that use them.
void main() {
  late Directory base;
  late AppDatabase db;
  late QuestionImageStore images;
  late ExamSetRepository repo;
  late DateTime now;

  setUp(() async {
    base = await Directory.systemTemp.createTemp('bode_images_');
    db = openTestDatabase();
    now = DateTime.now();
    images = QuestionImageStore(
      db,
      baseDirectory: () async => base,
      // Fast stand-in: the codec has its own tests.
      compress: (bytes) async => bytes,
      clock: () => now,
    );
    repo = ExamSetRepository(db, images: images);
  });

  tearDown(() async {
    await db.close();
    await base.delete(recursive: true);
  });

  Future<String> image() => images.importImage(Uint8List.fromList([1, 2, 3]));

  Future<bool> exists(String path) async =>
      (await images.resolve(path)).exists();

  Future<Question> addQuestion(
    String setId, {
    String? questionImage,
    String? optionImage,
  }) => repo.addQuestion(
    setId,
    content: 'Câu hỏi',
    imagePath: questionImage,
    options: [
      OptionDraft(content: 'A', imagePath: optionImage, isCorrect: true),
      const OptionDraft(content: 'B'),
      const OptionDraft(content: 'C'),
      const OptionDraft(content: 'D'),
    ],
  );

  test('US-12-AC1 an imported picture is stored compressed in the app '
      'folder and the database keeps only the relative path', () async {
    final real = QuestionImageStore(db, baseDirectory: () async => base);
    final photo = img.Image(width: 2400, height: 1200)
      ..clear(img.ColorRgb8(40, 90, 200));

    final path = await real.importImage(img.encodePng(photo));

    expect(path, startsWith('$questionImagesFolder/'));
    expect(path, endsWith('.jpg'));
    final file = await real.resolve(path);
    expect(file.path, startsWith(base.path));
    expect(await file.length(), lessThanOrEqualTo(maxIllustrationBytes));
    final stored = img.decodeJpg(await file.readAsBytes())!;
    expect(stored.width, 1600);
  });

  test('US-12-AC3 deleting a question deletes its question and answer '
      'pictures', () async {
    final set = await repo.createExamSet(title: 'Đề');
    final q = await image();
    final b = await image();
    final question = await addQuestion(
      set.id,
      questionImage: q,
      optionImage: b,
    );

    await repo.deleteQuestion(question.id);

    expect(await exists(q), isFalse);
    expect(await exists(b), isFalse);
  });

  test('US-12-AC3 a picture a duplicated set still uses is kept', () async {
    final set = await repo.createExamSet(title: 'Đề');
    final q = await image();
    final question = await addQuestion(set.id, questionImage: q);
    final copy = await repo.duplicateExamSet(set.id, title: 'Đề (bản sao)');

    await repo.deleteQuestion(question.id);
    expect(await exists(q), isTrue);

    final copied = (await repo.getQuestions(copy.id)).single;
    await repo.deleteQuestion(copied.question.id);
    expect(await exists(q), isFalse);
  });

  test('US-12-AC3 deleting a set keeps pictures until the undo window '
      'closes, then deletes them', () async {
    final set = await repo.createExamSet(title: 'Đề');
    final q = await image();
    final b = await image();
    await addQuestion(set.id, questionImage: q, optionImage: b);

    final deleted = await repo.deleteExamSet(set.id);
    expect(await exists(q), isTrue, reason: 'undo must still work');

    await repo.restoreExamSet(deleted!);
    expect(await exists(q), isTrue);

    final again = await repo.deleteExamSet(set.id);
    await repo.discardDeleted(again!);
    expect(await exists(q), isFalse);
    expect(await exists(b), isFalse);
  });

  test('US-12-AC3 lowering the question count deletes pictures of the '
      'removed questions only', () async {
    final set = await repo.createExamSet(title: 'Đề', questionCount: 2);
    final keep = await image();
    final drop = await image();
    await addQuestion(set.id, questionImage: keep);
    await addQuestion(set.id, optionImage: drop);
    final stored = (await repo.getExamSet(set.id))!;

    await repo.saveExamSetInfo(
      ExamSet(
        id: stored.id,
        shortId: stored.shortId,
        title: stored.title,
        maxScore: stored.maxScore,
        roundingStep: stored.roundingStep,
        status: stored.status,
        createdAt: stored.createdAt,
        questionCount: 1,
        updatedAt: stored.updatedAt,
      ),
      trimQuestions: true,
    );

    expect(await exists(keep), isTrue);
    expect(await exists(drop), isFalse);
  });

  test('replacing or removing a picture deletes the old file', () async {
    final set = await repo.createExamSet(title: 'Đề');
    final old = await image();
    final oldOption = await image();
    final question = await addQuestion(
      set.id,
      questionImage: old,
      optionImage: oldOption,
    );
    final replacement = await image();

    await repo.updateQuestion(
      Question(
        id: question.id,
        examSetId: question.examSetId,
        position: question.position,
        type: question.type,
        content: question.content,
        imagePath: replacement,
        lockOptionOrder: false,
      ),
      const [
        OptionDraft(content: 'A', isCorrect: true),
        OptionDraft(content: 'B'),
        OptionDraft(content: 'C'),
        OptionDraft(content: 'D'),
      ],
    );

    expect(await exists(old), isFalse);
    expect(await exists(oldOption), isFalse);
    expect(await exists(replacement), isTrue);
  });

  test('US-12-AC3 the start-up sweep deletes unused files of an earlier run '
      'and keeps used ones and this run\'s', () async {
    final set = await repo.createExamSet(title: 'Đề');
    final used = await image();
    final orphan = await image();
    await addQuestion(set.id, questionImage: used);
    // Written by an earlier run.
    final hourAgo = DateTime.now().subtract(const Duration(hours: 1));
    for (final path in [used, orphan]) {
      await (await images.resolve(path)).setLastModified(hourAgo);
    }
    final later = QuestionImageStore(db, baseDirectory: () async => base);
    final fresh = await later.importImage(
      img.encodePng(img.Image(width: 4, height: 4)),
    );

    final removed = await later.deleteOrphans();

    expect(removed, 1);
    expect(await exists(orphan), isFalse);
    expect(await exists(used), isTrue);
    expect(await exists(fresh), isTrue, reason: 'may be an unsaved pick');
  });

  test('paths outside the picture folder are never deleted', () async {
    final outside = File('${base.path}/app.db')..writeAsStringSync('x');

    await images.deleteUnused(['app.db', '$questionImagesFolder/../app.db']);

    expect(outside.existsSync(), isTrue);
  });
}
