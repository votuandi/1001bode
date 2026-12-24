import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/sheet_layout/sheet_layout.dart';
import '../../l10n/app_localizations.dart';

/// Loại phiếu chọn trên các màn dev: chỉ câu A–D (v1) hoặc 3 phần (v2).
enum SheetKind { fourOptions, threeParts }

/// Bộ chọn loại phiếu, dùng chung cho màn xem layout và màn in phiếu mẫu.
class SheetKindSelector extends StatelessWidget {
  const SheetKindSelector({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final SheetKind value;
  final ValueChanged<SheetKind>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final onChanged = this.onChanged;
    return SegmentedButton<SheetKind>(
      segments: [
        ButtonSegment(
          value: SheetKind.fourOptions,
          label: Text(l10n.sheetKindFourOptions),
        ),
        ButtonSegment(
          value: SheetKind.threeParts,
          label: Text(l10n.sheetKindThreeParts),
        ),
      ],
      selected: {value},
      onSelectionChanged: onChanged == null
          ? null
          : (selection) => onChanged(selection.single),
    );
  }
}

/// Ô nhập số câu của ba phần; giữ [TextEditingController] theo từng phần.
class SheetPartControllers {
  SheetPartControllers(SheetPartCounts initial)
    : _byPart = {
        for (final part in SheetPart.values)
          part: TextEditingController(text: '${initial.of(part)}'),
      };

  final Map<SheetPart, TextEditingController> _byPart;

  TextEditingController operator [](SheetPart part) => _byPart[part]!;

  /// Số câu đang nhập; ô trống tính là 0.
  SheetPartCounts get counts {
    int read(SheetPart part) => int.tryParse(this[part].text.trim()) ?? 0;
    return SheetPartCounts(
      multipleChoice: read(SheetPart.multipleChoice),
      trueFalse: read(SheetPart.trueFalse),
      shortAnswer: read(SheetPart.shortAnswer),
    );
  }

  set counts(SheetPartCounts value) {
    for (final part in SheetPart.values) {
      this[part].text = '${value.of(part)}';
    }
  }

  void dispose() {
    for (final controller in _byPart.values) {
      controller.dispose();
    }
  }
}

/// Ba ô nhập số câu phần I, II, III trên một hàng.
class SheetPartCountFields extends StatelessWidget {
  const SheetPartCountFields({
    super.key,
    required this.controllers,
    this.error,
    this.onChanged,
  });

  static Key fieldKey(SheetPart part) => Key('sheetPartCount.${part.name}');

  final SheetPartControllers controllers;
  final SheetLayoutException? error;
  final VoidCallback? onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final error = this.error;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final part in SheetPart.values) ...[
          if (part != SheetPart.values.first) const SizedBox(width: 12),
          Expanded(
            child: TextField(
              key: fieldKey(part),
              controller: controllers[part],
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                labelText: l10n.sheetPartCountLabel(part.numeral),
                // Lỗi của cả phiếu (không có câu nào) hiện ở ô đầu.
                errorText:
                    error != null &&
                        (error.part ?? SheetPart.values.first) == part
                    ? sheetLayoutErrorText(l10n, error)
                    : null,
                errorMaxLines: 3,
              ),
              onChanged: (_) => onChanged?.call(),
            ),
          ),
        ],
      ],
    );
  }
}

/// Câu báo lỗi tiếng Việt cho [e].
String sheetLayoutErrorText(AppLocalizations l10n, SheetLayoutException e) =>
    switch ((e.kind, e.part)) {
      (SheetLayoutErrorKind.tooManyQuestions, final part?) =>
        l10n.sheetPartTooManyQuestions(part.numeral, part.maxQuestions),
      (SheetLayoutErrorKind.tooManyQuestions, null) =>
        l10n.sheetLayoutTooManyQuestions(SheetV1.maxQuestions),
      (SheetLayoutErrorKind.tooFewQuestions, _) =>
        l10n.sheetLayoutTooFewQuestions(SheetV1.minQuestions),
      (SheetLayoutErrorKind.unsupportedVersion, _) =>
        l10n.sheetLayoutUnsupportedVersion(e.value),
    };
