import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/pdf/answer_sheet_pdf.dart';
import '../../core/sheet_layout/sheet_layout.dart';
import '../../l10n/app_localizations.dart';
import '../sheet_layout_preview/sheet_kind_fields.dart';
import 'sample_sheet_providers.dart';

/// Màn hình dev (chỉ bản debug): chọn loại phiếu, nhập số câu, mã đề, short_id
/// rồi tạo PDF phiếu trả lời mẫu để in thử (US-05, US-06, US-55).
class SampleSheetScreen extends ConsumerStatefulWidget {
  const SampleSheetScreen({super.key});

  static const initialQuestionCount = '40';
  static const initialPartCounts = SheetPartCounts(
    multipleChoice: 12,
    trueFalse: 4,
    shortAnswer: 6,
  );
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

  final _parts = SheetPartControllers(SampleSheetScreen.initialPartCounts);

  SheetKind _kind = SheetKind.fourOptions;
  SheetLayoutException? _countError;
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
    _parts.dispose();
    super.dispose();
  }

  Future<void> _generate() async {
    final l10n = AppLocalizations.of(context)!;
    final code = _code.text.trim();
    final shortId = _shortId.text.trim();

    SheetLayout? layout;
    SheetLayoutException? countError;
    try {
      layout = switch (_kind) {
        SheetKind.fourOptions => layoutFor(
          questionCount: int.tryParse(_count.text.trim()) ?? 0,
        ),
        SheetKind.threeParts => layoutForParts(_parts.counts),
      };
    } on SheetLayoutException catch (e) {
      countError = e;
    }

    final shortIdError = SheetQrPayload.isValidShortId(shortId)
        ? null
        : l10n.sampleSheetShortIdError;
    final codeError = SheetQrPayload.isValidVariantCode(code)
        ? null
        : l10n.sampleSheetVariantCodeError(SheetV1.variantCodeColumns);
    final payload = layout == null || shortIdError != null || codeError != null
        ? null
        : switch (layout.partCounts) {
            null => SheetQrPayload(
              shortId: shortId,
              variantCode: code,
              questionCount: layout.questionCount,
            ),
            final counts => SheetQrPayload.threeParts(
              shortId: shortId,
              variantCode: code,
              partCounts: counts,
            ),
          };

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
          parts: SheetPartTexts(
            multipleChoice: l10n.sheetPdfPartOne,
            trueFalse: l10n.sheetPdfPartTwo,
            shortAnswer: l10n.sheetPdfPartThree,
            question: l10n.sheetPdfQuestion,
            trueLabel: l10n.sheetPdfTrue,
            falseLabel: l10n.sheetPdfFalse,
          ),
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

  /// Đổi loại phiếu bỏ PDF đang xem để không chia sẻ nhầm loại cũ.
  void _setKind(SheetKind kind) => setState(() {
    _kind = kind;
    _countError = null;
    _failed = false;
    _pdf = null;
    _payload = null;
  });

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
    final countError = _countError;

    return Scaffold(
      // Bàn phím phủ lên bản xem trước thay vì ép phần nhập tràn khung.
      resizeToAvoidBottomInset: false,
      appBar: AppBar(title: Text(l10n.sampleSheetTitle)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SheetKindSelector(
                value: _kind,
                onChanged: _busy ? null : _setKind,
              ),
              const SizedBox(height: 12),
              if (_kind == SheetKind.fourOptions)
                TextField(
                  key: const Key('sampleSheetQuestionCount'),
                  controller: _count,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    labelText: l10n.sheetLayoutQuestionCountLabel,
                    errorText: countError == null
                        ? null
                        : sheetLayoutErrorText(l10n, countError),
                    errorMaxLines: 2,
                  ),
                )
              else
                SheetPartCountFields(controllers: _parts, error: countError),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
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
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      key: const Key('sampleSheetShortId'),
                      controller: _shortId,
                      textCapitalization: TextCapitalization.characters,
                      inputFormatters: [_UpperCaseFormatter()],
                      decoration: InputDecoration(
                        labelText: l10n.sampleSheetShortIdLabel,
                        errorText: _shortIdError,
                        errorMaxLines: 2,
                      ),
                    ),
                  ),
                ],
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
