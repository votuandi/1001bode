import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/pdf/exam_package_pdf.dart';
import '../../../data/providers.dart';
import '../../../data/repositories/exam_set_repository.dart';
import '../../../data/repositories/settings_repository.dart';
import '../../../data/repositories/variant_repository.dart';
import '../../../domain/exam_set.dart';
import '../../../domain/variant_preview.dart';
import '../../../l10n/app_localizations.dart';
import '../exam_paper_data.dart';
import '../exam_paper_providers.dart';
import 'export_options.dart';
import 'export_package_data.dart';

/// Builds the files of a package; [onProgress] hears (variants done, all).
typedef PackageBuilder = Future<List<ExportedPdf>> Function(
  ExamPackageRequest request,
  void Function(int done, int total) onProgress,
);

/// A built file, written to the app's cache.
class SavedPdf {
  const SavedPdf({
    required this.kind,
    required this.fileName,
    required this.path,
    required this.pageCount,
    required this.sizeBytes,
    required this.codes,
    required this.copies,
  });

  final ExportedPdfKind kind;
  final String fileName;
  final String path;
  final int pageCount;
  final int sizeBytes;
  final List<int> codes;
  final int copies;

  /// Printed for the students (everything but the answer key).
  bool get forStudents => kind != ExportedPdfKind.answerKey;

  Future<Uint8List> read() => File(path).readAsBytes();
}

/// Exported files live in one folder of the app's cache. Each export
/// replaces the previous one, and leaving the S13 screen empties it, so no
/// PDF lingers once shared (docs/agents/playbooks/pdf-and-print.md).
class ExportFileStore {
  ExportFileStore(this._folder);

  final Future<Directory> Function() _folder;

  /// Empties the folder, then writes [files] into it.
  Future<List<SavedPdf>> replaceWith(List<ExportedPdf> files) async {
    await clear();
    final dir = await (await _folder()).create(recursive: true);
    return [
      for (final f in files)
        await () async {
          final file = File('${dir.path}/${f.fileName}');
          await file.writeAsBytes(f.bytes, flush: true);
          return SavedPdf(
            kind: f.kind,
            fileName: f.fileName,
            path: file.path,
            pageCount: f.pageCount,
            sizeBytes: f.bytes.length,
            codes: f.codes,
            copies: f.copies,
          );
        }(),
    ];
  }

  Future<void> clear() async {
    final dir = await _folder();
    if (await dir.exists()) await dir.delete(recursive: true);
  }
}

/// Exports a locked exam set (US-21): reads what is stored, builds the
/// package, writes the files and records the first export as "đã phát
/// hành" (US-21-AC4).
class PdfExporter {
  PdfExporter({
    required this.examSets,
    required this.variants,
    required this.settings,
    required this.loadImages,
    required this.build,
    required this.store,
  });

  final ExamSetRepository examSets;
  final VariantRepository variants;
  final SettingsRepository settings;
  final PaperImageLoader loadImages;
  final PackageBuilder build;
  final ExportFileStore store;

  /// Throws [VariantMismatch] when the set or a picked code is gone or does
  /// not fit the questions, [MissingPaperImage] when a picture is missing.
  Future<List<SavedPdf>> export(
    String examSetId,
    ExportOptions options,
    AppLocalizations l10n, {
    void Function(int done, int total)? onProgress,
  }) async {
    final examSet = await examSets.getExamSet(examSetId);
    if (examSet == null || examSet.status != ExamSetStatus.locked) {
      throw VariantMismatch('Exam set $examSetId has no variants to export');
    }
    refuseThreeParts(examSet);
    final questions = await examSets.getQuestions(examSetId);
    final stored = await variants.watchVariants(examSetId).first;
    final header = await settings.getPrintHeader();
    final images = !options.withPaper
        ? const <String, Uint8List>{}
        : await loadImages(paperImagePaths(questions));
    final request = examPackageRequest(
      examSet: examSet,
      printHeader: header,
      variants: stored,
      questions: questions,
      images: images,
      l10n: l10n,
      options: options,
    );
    final files = await build(request, onProgress ?? (_, _) {});
    final saved = await store.replaceWith(files);
    await examSets.markPublished(examSetId);
    return saved;
  }
}

final exportFileStoreProvider = Provider<ExportFileStore>(
  (ref) => ExportFileStore(
    () async => Directory('${(await getTemporaryDirectory()).path}/exports'),
  ),
);

/// Builds in a background isolate (US-21-AC3); tests replace it.
final examPackageBuilderProvider = Provider<PackageBuilder>(
  (ref) =>
      (request, onProgress) async => buildExamPackageInIsolate(
        request,
        await ref.read(examPaperFontsProvider.future),
        onProgress: onProgress,
      ),
);

final pdfExporterProvider = Provider<PdfExporter>(
  (ref) => PdfExporter(
    examSets: ref.watch(examSetRepositoryProvider),
    variants: ref.watch(variantRepositoryProvider),
    settings: ref.watch(settingsRepositoryProvider),
    loadImages: ref.watch(paperImageLoaderProvider),
    build: ref.watch(examPackageBuilderProvider),
    store: ref.watch(exportFileStoreProvider),
  ),
);

/// Print, share and save of exported files; only ever on the teacher's tap
/// (AGENTS.md rule 7). Tests replace it.
class PdfFileActions {
  const PdfFileActions();

  static const _downloads = MethodChannel('vn.bode1001/downloads');

  /// System print dialog, one file after the other, A4 at 100%.
  Future<void> print(List<SavedPdf> files) async {
    for (final f in files) {
      final bytes = await f.read();
      await Printing.layoutPdf(name: f.fileName, onLayout: (_) async => bytes);
    }
  }

  /// System share sheet with every file.
  Future<void> share(List<SavedPdf> files) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [
          for (final f in files)
            XFile(f.path, name: f.fileName, mimeType: 'application/pdf'),
        ],
        fileNameOverrides: [for (final f in files) f.fileName],
      ),
    );
  }

  /// Android 10+: copies the files into Download. Elsewhere (iOS, older
  /// Android) opens the share sheet, whose "Lưu vào Tệp" saves them; returns
  /// false then.
  Future<bool> save(List<SavedPdf> files) async {
    if (Platform.isAndroid) {
      try {
        for (final f in files) {
          await _downloads.invokeMethod<String>('savePdf', {
            'path': f.path,
            'name': f.fileName,
          });
        }
        return true;
      } on PlatformException catch (e) {
        if (e.code != 'unsupported') rethrow;
      }
    }
    await share(files);
    return false;
  }
}

final pdfFileActionsProvider = Provider<PdfFileActions>(
  (ref) => const PdfFileActions(),
);
