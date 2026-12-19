import 'dart:io';
import 'dart:typed_data';

import 'package:bode1001/core/vision/sheet_scan_service.dart';
import 'package:bode1001/data/database.dart';
import 'package:bode1001/data/providers.dart';
import 'package:bode1001/data/repositories/sample_exam_set_repository.dart';
import 'package:bode1001/data/submission_images.dart';
import 'package:bode1001/domain/sample_exam_set.dart';
import 'package:bode1001/features/grading/live_scan_session.dart';
import 'package:bode1001/features/grading/submission_recorder.dart';
import 'package:bode1001/features/onboarding/sample_sheet_pdf.dart';
import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:omr/omr.dart';
import 'package:opencv_dart/opencv.dart' as cv;
import 'package:printing/printing.dart';

/// Độ phân giải raster: 200 dpi (~7,9 px/mm), gần ảnh chụp A4 bằng điện thoại.
const _dpi = 200.0;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('US-33-AC3: phiếu mẫu tô sẵn, raster bằng pdfium rồi chấm bằng '
      'pipeline thật, ra 8/10, SBD 123456, mã đề 101', (tester) async {
    final images = await Directory.systemTemp.createTemp('sample_sheet');
    addTearDown(() => images.delete(recursive: true));
    final container = ProviderContainer(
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
        submissionImageStoreProvider.overrideWithValue(
          SubmissionImageStore(baseDirectory: () async => images),
        ),
      ],
    );
    addTearDown(container.dispose);

    final set = await SampleExamSetRepository(
      container.read(appDatabaseProvider),
    ).ensureSampleExamSet(title: 'Bộ đề mẫu – Toán 10');
    final pdf = await container.read(sampleSheetPdfProvider(set.id).future);
    expect(pdf, isNotNull);

    final page = (await Printing.raster(pdf!.pdf, dpi: _dpi).toList()).single;
    final gray = _onWhitePaper(page);
    final (ok, jpeg) = cv.imencode('.jpg', gray);
    gray.dispose();
    expect(ok, isTrue);

    final variants = await container
        .read(variantRepositoryProvider)
        .watchVariants(set.id)
        .first;
    final read = await scanForExamSetInIsolate(
      ExamSetTarget(
        shortId: set.shortId,
        variantQuestionCounts: {
          for (final v in variants) v.code: v.answerKey.length,
        },
      ),
      jpeg,
    );
    expect(read, isA<ScanSuccess>(), reason: '$read');
    read as ScanSuccess;
    expect(read.variantCode, '$sampleSheetVariantCode');
    expect(read.studentId.value, sampleStudentCode);

    final outcome = await container.read(recordSheetProvider)(set.id, read);
    expect(outcome, isA<CaptureGraded>());
    final grade = (outcome as CaptureGraded).grade;
    expect(grade.reviewCount, 0);
    expect(grade.correctCount, sampleCorrectCount);
    expect(grade.correctCount, 8);
    expect(grade.questionCount, 10);
    expect(grade.score, 8);
  });
}

/// Đổi ảnh RGBA nền trong suốt sang ảnh xám trên nền trắng.
cv.Mat _onWhitePaper(PdfRaster page) {
  final rgba = page.pixels;
  final out = Uint8List(page.width * page.height);
  for (var i = 0, j = 0; i < out.length; i++, j += 4) {
    final luma =
        (rgba[j] * 299 + rgba[j + 1] * 587 + rgba[j + 2] * 114) ~/ 1000;
    final alpha = rgba[j + 3];
    out[i] = (luma * alpha + 255 * (255 - alpha)) ~/ 255;
  }
  return cv.Mat.fromList(page.height, page.width, cv.MatType.CV_8UC1, out);
}
