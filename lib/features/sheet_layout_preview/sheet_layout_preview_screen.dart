import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/sheet_layout/sheet_layout.dart';
import '../../l10n/app_localizations.dart';
import 'sheet_layout_painter.dart';

/// Màn hình dev (chỉ bản debug): nhập số câu, vẽ SheetLayout tương ứng.
class SheetLayoutPreviewScreen extends StatefulWidget {
  const SheetLayoutPreviewScreen({super.key});

  static const initialQuestionCount = 10;
  static const quickPicks = [10, 40, 60];

  @override
  State<SheetLayoutPreviewScreen> createState() =>
      _SheetLayoutPreviewScreenState();
}

class _SheetLayoutPreviewScreenState extends State<SheetLayoutPreviewScreen> {
  final _controller = TextEditingController(
    text: '${SheetLayoutPreviewScreen.initialQuestionCount}',
  );

  SheetLayout? _layout;
  SheetLayoutException? _error;

  @override
  void initState() {
    super.initState();
    _apply(_controller.text);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _apply(String text) {
    final count = int.tryParse(text.trim()) ?? 0;
    setState(() {
      try {
        _layout = layoutFor(questionCount: count);
        _error = null;
      } on SheetLayoutException catch (e) {
        _layout = null;
        _error = e;
      }
    });
  }

  void _pick(int count) {
    _controller.text = '$count';
    _apply(_controller.text);
  }

  String _errorText(AppLocalizations l10n, SheetLayoutException e) =>
      switch (e.kind) {
        SheetLayoutErrorKind.tooManyQuestions =>
          l10n.sheetLayoutTooManyQuestions(SheetV1.maxQuestions),
        SheetLayoutErrorKind.tooFewQuestions => l10n.sheetLayoutTooFewQuestions(
          SheetV1.minQuestions,
        ),
        SheetLayoutErrorKind.unsupportedVersion =>
          l10n.sheetLayoutUnsupportedVersion(e.value),
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tokens = theme.extension<BodeColorTokens>() ?? BodeColorTokens.light;
    final layout = _layout;
    final error = _error;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.sheetLayoutPreviewTitle)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                key: const Key('sheetLayoutQuestionCount'),
                controller: _controller,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  labelText: l10n.sheetLayoutQuestionCountLabel,
                  errorText: error == null ? null : _errorText(l10n, error),
                ),
                onChanged: _apply,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final n in SheetLayoutPreviewScreen.quickPicks)
                    ActionChip(label: Text('$n'), onPressed: () => _pick(n)),
                ],
              ),
              const SizedBox(height: 8),
              if (layout != null) ...[
                Text(
                  l10n.sheetLayoutSummary(
                    layout.version,
                    layout.answerBlocks.length,
                    layout.allBubbles.length,
                  ),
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
