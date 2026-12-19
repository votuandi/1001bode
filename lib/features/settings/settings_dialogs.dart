import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../l10n/app_localizations.dart';

/// One value of a "Mặc định cho bộ đề mới" row picked from a short list
/// (T01). Returns the picked value, or null when dismissed.
Future<T?> showSettingsChoiceDialog<T>(
  BuildContext context, {
  required String title,
  required String? hint,
  required T selected,
  required List<(T, String)> options,
  required String keyPrefix,
}) => showDialog<T>(
  context: context,
  builder: (context) {
    final theme = Theme.of(context);
    final tokens = BodeColorTokens.of(context);
    return AlertDialog(
      scrollable: true,
      title: Text(title),
      contentPadding: EdgeInsets.only(top: BodeSpacing.of(context).sm),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (hint != null)
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: BodeSpacing.of(context).lg,
              ),
              child: Text(
                hint,
                style: theme.textTheme.bodyMedium!.copyWith(
                  color: tokens.textMuted,
                ),
              ),
            ),
          RadioGroup<T>(
            groupValue: selected,
            onChanged: (value) => Navigator.of(context).pop(value),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final (index, (value, label)) in options.indexed)
                  RadioListTile<T>(
                    key: Key('$keyPrefix-$index'),
                    value: value,
                    title: Text(label),
                  ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(AppLocalizations.of(context)!.actionCancel),
        ),
      ],
    );
  },
);

/// A number typed for a "Mặc định cho bộ đề mới" row. [parse] returns the
/// value, or the error to show under the field. Returns null when cancelled.
Future<T?> showSettingsNumberDialog<T>(
  BuildContext context, {
  required String title,
  required String? hint,
  required String initial,
  required bool decimal,
  required ({T? value, String? error}) Function(String text) parse,
  required String fieldKey,
}) => showDialog<T>(
  context: context,
  builder: (context) => _NumberDialog<T>(
    title: title,
    hint: hint,
    initial: initial,
    decimal: decimal,
    parse: parse,
    fieldKey: fieldKey,
  ),
);

class _NumberDialog<T> extends StatefulWidget {
  const _NumberDialog({
    required this.title,
    required this.hint,
    required this.initial,
    required this.decimal,
    required this.parse,
    required this.fieldKey,
  });

  final String title;
  final String? hint;
  final String initial;
  final bool decimal;
  final ({T? value, String? error}) Function(String text) parse;
  final String fieldKey;

  @override
  State<_NumberDialog<T>> createState() => _NumberDialogState<T>();
}

class _NumberDialogState<T> extends State<_NumberDialog<T>> {
  late final _controller = TextEditingController(text: widget.initial)
    ..selection = TextSelection(
      baseOffset: 0,
      extentOffset: widget.initial.length,
    );
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final result = widget.parse(_controller.text);
    if (result.value case final value?) {
      Navigator.of(context).pop(value);
    } else {
      setState(() => _error = result.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hint = widget.hint;
    return AlertDialog(
      scrollable: true,
      title: Text(widget.title),
      content: TextField(
        key: Key(widget.fieldKey),
        controller: _controller,
        autofocus: true,
        keyboardType: TextInputType.numberWithOptions(decimal: widget.decimal),
        inputFormatters: [
          FilteringTextInputFormatter.allow(
            RegExp(widget.decimal ? r'[0-9.,]' : r'[0-9]'),
          ),
        ],
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _submit(),
        onChanged: (_) {
          if (_error != null) setState(() => _error = null);
        },
        decoration: InputDecoration(helperText: hint, errorText: _error),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(
          key: Key('${widget.fieldKey}-save'),
          onPressed: _submit,
          child: Text(l10n.actionSave),
        ),
      ],
    );
  }
}
