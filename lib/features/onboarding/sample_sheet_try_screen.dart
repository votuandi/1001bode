import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';

import '../../app/theme.dart';
import '../../domain/sample_exam_set.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/app_button.dart';
import '../../ui/empty_state.dart';
import '../pdf/sample_sheet_providers.dart';
import 'sample_sheet_pdf.dart';

/// Prints the sample sheet through the system dialog; tests replace it.
typedef SampleSheetPrinterFn = Future<void> Function(
  Uint8List bytes,
  String name,
);

final sampleSheetPrinterProvider = Provider<SampleSheetPrinterFn>(
  (ref) => (bytes, name) async {
    await Printing.layoutPdf(name: name, onLayout: (_) async => bytes);
  },
);

/// The filled sample sheet of the onboarding sample set (US-33): open it on
/// a computer screen or print it, then grade it with the camera.
class SampleSheetTryScreen extends ConsumerWidget {
  const SampleSheetTryScreen({super.key, required this.examSetId});

  final String examSetId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    final sheet = ref.watch(sampleSheetPdfProvider(examSetId));
    final ready = sheet.value;

    Future<void> run(
      Future<void> Function(Uint8List bytes, String name) action,
    ) async {
      if (ready == null) return;
      final name = l10n.sampleSheetFileName(ready.examSet.shortId);
      try {
        await action(ready.pdf, name);
      } catch (_) {
        // The system dialog was closed or is missing; nothing to undo.
      }
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.sampleSheetScreenTitle)),
      body: SafeArea(
        child: switch (sheet) {
          AsyncData(value: final data?) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  spacing.screenPaddingX,
                  spacing.sm,
                  spacing.screenPaddingX,
                  spacing.sm,
                ),
                child: Text(
                  l10n.sampleSheetScreenHint(
                    data.examSet.title,
                    sampleCorrectCount,
                    sampleQuestions.length,
                    sampleStudentCode,
                  ),
                  key: const Key('sampleSheetHint'),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: tokens.textMuted,
                  ),
                ),
              ),
              Expanded(
                child: KeyedSubtree(
                  key: const Key('sampleSheetTryPreview'),
                  child: ref.watch(pdfPreviewBuilderProvider)(data.pdf),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(spacing.screenPaddingX),
                child: Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        key: const Key('sampleSheetPrint'),
                        label: l10n.sampleSheetPrint,
                        icon: Icons.print_outlined,
                        onPressed: () =>
                            run(ref.read(sampleSheetPrinterProvider)),
                      ),
                    ),
                    SizedBox(width: spacing.sm),
                    Expanded(
                      child: AppButton(
                        key: const Key('sampleSheetShareTry'),
                        label: l10n.sampleSheetShareAction,
                        icon: Icons.share_outlined,
                        variant: AppButtonVariant.secondary,
                        onPressed: () => run(ref.read(pdfSharerProvider)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          AsyncData() => EmptyState(
            icon: Icons.search_off,
            title: l10n.sampleSheetMissing,
            message: l10n.sampleSheetMissingMessage,
          ),
          AsyncError() => EmptyState(
            icon: Icons.error_outline,
            title: l10n.sampleSheetLoadError,
            message: l10n.sampleSheetLoadErrorMessage,
            action: AppButton(
              label: l10n.sampleSheetRetry,
              onPressed: () =>
                  ref.invalidate(sampleSheetPdfProvider(examSetId)),
            ),
          ),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ),
    );
  }
}
