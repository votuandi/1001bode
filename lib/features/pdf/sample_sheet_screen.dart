import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/pdf/answer_sheet_pdf.dart';
import '../../core/sheet_layout/sheet_layout.dart';
import '../../l10n/app_localizations.dart';
import 'sample_sheet_providers.dart';

/// Màn hình dev (chỉ bản debug): nhập số câu, mã đề, short_id rồi tạo PDF
/// phiếu trả lời mẫu để in thử (US-05, US-06).
class SampleSheetScreen extends ConsumerStatefulWidget {
  const SampleSheetScreen({super.key});

  static const initialQuestionCount = '40';
  static const initialVariantCode = '101';
  static const initialShortId = 'ABC123';

  @override
  ConsumerState<SampleSheetScreen> createState() => _SampleSheetScreenState();
}

class _SampleSheetScreenState extends ConsumerState<SampleSheetScreen> {
  final _count = TextEditingController(
    text: SampleSheetScreen.initialQuestionCount,
  );
  final _code = TextEditingController(
    text: SampleSheetScreen.initialVariantCode,
  );
  final _shortId = TextEditingController(
    text: SampleSheetScreen.initialShortId,
  );

  String? _countError;
  String? _codeError;
  String? _shortIdError;
  bool _busy = false;
  bool _failed = false;
  Uint8List? _pdf;
  SheetQrPayload? _payload;

  @override
  void dispose() {
    _count.dispose();
    _code.dispose();
    _shortId.dispose();
    super.dispose();
  }

  Future<void> _generate() async {
    final l10n = AppLocalizations.of(context)!;
    final count = int.tryParse(_count.text.trim()) ?? 0;
    final code = _code.text.trim();
    final shortId = _shortId.text.trim();

    SheetLayout? layout;
    String? countError;
    try {
      layout = layoutFor(questionCount: count);
    } on SheetLayoutException catch (e) {
      countError = switch (e.kind) {
        SheetLayoutErrorKind.tooManyQuestions =>
          l10n.sheetLayoutTooManyQuestions(SheetV1.maxQuestions),
        SheetLayoutErrorKind.tooFewQuestions => l10n.sheetLayoutTooFewQuestions(
          SheetV1.minQuestions,
        ),
        SheetLayoutErrorKind.unsupportedVersion =>
          l10n.sheetLayoutUnsupportedVersion(e.value),
      };
    }

    final shortIdError = SheetQrPayload.isValidShortId(shortId)
        ? null
        : l10n.sampleSheetShortIdError;
    final codeError = SheetQrPayload.isValidVariantCode(code)
        ? null
        : l10n.sampleSheetVariantCodeError(SheetV1.variantCodeColumns);
    final payload = layout == null || shortIdError != null || codeError != null
        ? null
        : SheetQrPayload(
            shortId: shortId,
            variantCode: code,
            questionCount: layout.questionCount,
          );

    setState(() {
      _countError = countError;
      _codeError = codeError;
      _shortIdError = shortIdError;
      _failed = false;
      // Không giữ PDF cũ khi ô nhập đã đổi và không hợp lệ.
      if (payload == null) {
        _pdf = null;
        _payload = null;
      }
    });
    if (layout == null || payload == null) return;

    setState(() => _busy = true);
    try {
      final fonts = await ref.read(answerSheetFontsProvider.future);
      final bytes = await buildAnswerSheetPdf(
        layout: layout,
        payload: payload,
        texts: AnswerSheetTexts(
          title: l10n.sheetPdfTitle,
          name: l10n.sheetPdfName,
          className: l10n.sheetPdfClass,
          studentId: l10n.sheetPdfStudentId,
          variantCode: l10n.sheetPdfVariantCode,
          instructions: l10n.sheetPdfInstructions,
        ),
        fonts: fonts,
      );
      if (!mounted) return;
      setState(() {
        _pdf = bytes;
        _payload = payload;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _pdf = null;
        _failed = true;
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _share() async {
    final pdf = _pdf;
    final payload = _payload;
    if (pdf == null || payload == null) return;
    final l10n = AppLocalizations.of(context)!;
    await ref.read(pdfSharerProvider)(
      pdf,
      l10n.sheetPdfFileName(payload.shortId, payload.variantCode),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tokens = theme.extension<BodeColorTokens>() ?? BodeColorTokens.light;
    final pdf = _pdf;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.sampleSheetTitle)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextField(
                      key: const Key('sampleSheetQuestionCount'),
                      controller: _count,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: InputDecoration(
                        labelText: l10n.sheetLayoutQuestionCountLabel,
                        errorText: _countError,
                        errorMaxLines: 2,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      key: const Key('sampleSheetVariantCode'),
                      controller: _code,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: InputDecoration(
                        labelText: l10n.sampleSheetVariantCodeLabel,
                        errorText: _codeError,
                        errorMaxLines: 2,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                key: const Key('sampleSheetShortId'),
                controller: _shortId,
                textCapitalization: TextCapitalization.characters,
                inputFormatters: [_UpperCaseFormatter()],
                decoration: InputDecoration(
                  labelText: l10n.sampleSheetShortIdLabel,
                  errorText: _shortIdError,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      key: const Key('sampleSheetGenerate'),
                      onPressed: _busy ? null : _generate,
                      child: Text(l10n.sampleSheetGenerate),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.tonal(
                      key: const Key('sampleSheetShare'),
                      onPressed: pdf == null || _busy ? null : _share,
                      child: Text(l10n.sampleSheetShare),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: _busy
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const CircularProgressIndicator(),
                            const SizedBox(height: 12),
                            Text(l10n.sampleSheetGenerating),
                          ],
                        ),
                      )
                    : _failed
                    ? Center(
                        child: Text(
                          l10n.sampleSheetGenerateError,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: tokens.wrong,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      )
                    : pdf == null
                    ? Center(
                        child: Text(
                          l10n.sampleSheetEmptyHint,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: tokens.textMuted,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      )
                    : KeyedSubtree(
                        key: const Key('sampleSheetPreview'),
                        child: ref.watch(pdfPreviewBuilderProvider)(pdf),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UpperCaseFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) => newValue.copyWith(text: newValue.text.toUpperCase());
}
