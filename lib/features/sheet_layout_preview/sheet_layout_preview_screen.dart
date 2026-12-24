import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/sheet_layout/sheet_layout.dart';
import '../../l10n/app_localizations.dart';
import 'sheet_kind_fields.dart';
import 'sheet_layout_painter.dart';

/// Màn hình dev (chỉ bản debug): chọn loại phiếu, nhập số câu, vẽ SheetLayout
/// tương ứng.
class SheetLayoutPreviewScreen extends StatefulWidget {
  const SheetLayoutPreviewScreen({super.key});

  static const initialQuestionCount = 10;
  static const quickPicks = [10, 40, 60];
  static const initialPartCounts = SheetPartCounts(
    multipleChoice: 12,
    trueFalse: 4,
    shortAnswer: 6,
  );
  static const partQuickPicks = [
    initialPartCounts,
    SheetPartCounts(multipleChoice: 18, trueFalse: 4, shortAnswer: 6),
    SheetPartCounts(multipleChoice: 40, trueFalse: 8, shortAnswer: 6),
  ];

  @override
  State<SheetLayoutPreviewScreen> createState() =>
      _SheetLayoutPreviewScreenState();
}

class _SheetLayoutPreviewScreenState extends State<SheetLayoutPreviewScreen> {
  final _controller = TextEditingController(
    text: '${SheetLayoutPreviewScreen.initialQuestionCount}',
  );

  final _parts = SheetPartControllers(
    SheetLayoutPreviewScreen.initialPartCounts,
  );

  SheetKind _kind = SheetKind.fourOptions;
  SheetLayout? _layout;
  SheetLayoutException? _error;

  @override
  void initState() {
    super.initState();
    _apply();
  }

  @override
  void dispose() {
    _controller.dispose();
    _parts.dispose();
    super.dispose();
  }

  void _apply() {
    setState(() {
      try {
        _layout = switch (_kind) {
          SheetKind.fourOptions => layoutFor(
            questionCount: int.tryParse(_controller.text.trim()) ?? 0,
          ),
          SheetKind.threeParts => layoutForParts(_parts.counts),
        };
        _error = null;
      } on SheetLayoutException catch (e) {
        _layout = null;
        _error = e;
      }
    });
  }

  void _pick(int count) {
    _controller.text = '$count';
    _apply();
  }

  void _pickParts(SheetPartCounts counts) {
    _parts.counts = counts;
    _apply();
  }

  String _summary(AppLocalizations l10n, SheetLayout layout) =>
      layout.partCounts == null
      ? l10n.sheetLayoutSummary(
          layout.version,
          layout.answerBlocks.length,
          layout.allBubbles.length,
        )
      : l10n.sheetPartsSummary(
          layout.version,
          layout.partTitles.length,
          layout.allBubbles.length,
        );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tokens = theme.extension<BodeColorTokens>() ?? BodeColorTokens.light;
    final layout = _layout;
    final error = _error;

    return Scaffold(
      // Bàn phím phủ lên bản xem trước thay vì ép phần nhập tràn khung.
      resizeToAvoidBottomInset: false,
      appBar: AppBar(title: Text(l10n.sheetLayoutPreviewTitle)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SheetKindSelector(
                value: _kind,
                onChanged: (kind) {
                  _kind = kind;
                  _apply();
                },
              ),
              const SizedBox(height: 12),
              if (_kind == SheetKind.fourOptions)
                TextField(
                  key: const Key('sheetLayoutQuestionCount'),
                  controller: _controller,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    labelText: l10n.sheetLayoutQuestionCountLabel,
                    errorText: error == null
                        ? null
                        : sheetLayoutErrorText(l10n, error),
                  ),
                  onChanged: (_) => _apply(),
                )
              else
                SheetPartCountFields(
                  controllers: _parts,
                  error: error,
                  onChanged: _apply,
                ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  if (_kind == SheetKind.fourOptions)
                    for (final n in SheetLayoutPreviewScreen.quickPicks)
                      ActionChip(label: Text('$n'), onPressed: () => _pick(n))
                  else
                    for (final c in SheetLayoutPreviewScreen.partQuickPicks)
                      ActionChip(
                        label: Text('$c'),
                        onPressed: () => _pickParts(c),
                      ),
                ],
              ),
              const SizedBox(height: 8),
              if (layout != null) ...[
                Text(
                  _summary(l10n, layout),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: tokens.textMuted,
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: InteractiveViewer(
                    maxScale: 6,
                    child: Center(
                      child: AspectRatio(
                        aspectRatio: layout.pageWidth / layout.pageHeight,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            border: Border.all(color: tokens.border),
                          ),
                          child: CustomPaint(
                            key: const Key('sheetLayoutCanvas'),
                            painter: SheetLayoutPainter(
                              layout: layout,
                              paperColor: tokens.surface,
                              inkColor: tokens.text,
                              mutedColor: tokens.textMuted,
                              accentColor: tokens.primary,
                              labelFillColor: tokens.primarySoft,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ] else
                const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
