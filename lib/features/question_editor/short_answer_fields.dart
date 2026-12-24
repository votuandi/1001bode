import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/short_answer.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/labeled_text_field.dart';
import 'question_form.dart';

/// The answer fields of a short-answer question (US-57): one per accepted
/// writing, at least one. Owned by the editor screen like its other text
/// controllers; notifies when a field is added or removed.
class ShortAnswerInputs extends ChangeNotifier {
  ShortAnswerInputs() {
    _fields.add(_Field(''));
  }

  final _fields = <_Field>[];

  /// What the fields hold, blank ones included.
  List<String> get texts => [for (final f in _fields) f.text.text];

  /// Shows the [answers] of a loaded question.
  void fill(List<String> answers) {
    _drop([..._fields]);
    _fields.addAll([
      for (final a in answers.isEmpty ? const [''] : answers) _Field(a),
    ]);
    notifyListeners();
  }

  /// Adds a field for one more writing and moves there.
  void _addBlank() {
    final field = _Field('');
    _fields.add(field);
    notifyListeners();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_fields.contains(field)) field.focus.requestFocus();
    });
  }

  /// Puts [answer] in a blank field, or in a new one.
  void _accept(String answer) {
    final blank = _fields.where((f) => f.text.text.isEmpty).firstOrNull;
    if (blank != null) {
      blank.text.text = answer;
    } else {
      _fields.add(_Field(answer));
    }
    notifyListeners();
  }

  void _remove(_Field field) {
    _drop([field]);
    notifyListeners();
  }

  void _drop(List<_Field> fields) {
    _fields.removeWhere(fields.contains);
    // Their text fields are still on screen until the next frame.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final f in fields) {
        f.dispose();
      }
    });
  }

  /// Moves to the first answer that cannot be accepted, else the first one.
  void focusFirstProblem() {
    final i = shortAnswerProblems(texts).indexWhere((p) => p != null);
    _fields[i < 0 ? 0 : i].focus.requestFocus();
  }

  @override
  void dispose() {
    for (final f in _fields) {
      f.dispose();
    }
    super.dispose();
  }
}

class _Field {
  _Field(String answer) : text = TextEditingController(text: answer);

  final TextEditingController text;
  final focus = FocusNode();

  void dispose() {
    text.dispose();
    focus.dispose();
  }
}

/// Writes what is typed the way the sheet has it (US-57-AC2).
class ShortAnswerFormatter extends TextInputFormatter {
  const ShortAnswerFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = normalizeShortAnswer(newValue.text);
    if (text == newValue.text) return newValue;
    final cursor = newValue.selection.extentOffset;
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(
        offset: cursor < 0
            ? text.length
            : normalizeShortAnswer(newValue.text.substring(0, cursor)).length,
      ),
    );
  }
}

/// "Đáp số": the accepted writings, and below them other writings of the
/// same values to tap. Nothing is accepted that the teacher did not type or
/// tap (US-57-AC3).
class ShortAnswerFields extends StatelessWidget {
  const ShortAnswerFields({
    super.key,
    required this.inputs,
    required this.onChanged,
    this.readOnly = false,
    this.showMissing = false,
  });

  final ShortAnswerInputs inputs;

  /// Every field's text after an edit, blank ones included.
  final ValueChanged<List<String>> onChanged;
  final bool readOnly;
  final bool showMissing;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: inputs,
    builder: (context, _) {
      final l10n = AppLocalizations.of(context)!;
      final spacing = BodeSpacing.of(context);
      final theme = Theme.of(context);
      final texts = inputs.texts;
      final problems = shortAnswerProblems(texts);
      final suggestions = readOnly
          ? const <String>[]
          : shortAnswerSuggestions(texts);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FieldLabel(label: l10n.shortAnswerLabel),
          SizedBox(height: spacing.xxs),
          Text(l10n.shortAnswerHelp, style: theme.textTheme.bodySmall),
          for (final (i, field) in inputs._fields.indexed) ...[
            SizedBox(height: spacing.xs),
            ListenableBuilder(
              key: ObjectKey(field),
              listenable: field.focus,
              builder: (context, _) =>
                  _row(context, l10n, i, field, problems[i], texts),
            ),
          ],
          if (suggestions.isNotEmpty) ...[
            SizedBox(height: spacing.sm),
            Text(l10n.shortAnswerSuggestions, style: theme.textTheme.bodySmall),
            SizedBox(height: spacing.xxs),
            Wrap(
              spacing: spacing.xs,
              children: [
                for (final s in suggestions)
                  ActionChip(
                    key: Key('shortAnswerSuggestion-$s'),
                    avatar: const Icon(Icons.add),
                    label: Text(s),
                    tooltip: l10n.shortAnswerAccept(s),
                    onPressed: () {
                      inputs._accept(s);
                      onChanged(inputs.texts);
                    },
                  ),
              ],
            ),
          ],
          if (!readOnly)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                key: const Key('shortAnswerAdd'),
                icon: const Icon(Icons.add),
                label: Text(l10n.shortAnswerAdd),
                // One empty field at a time is enough.
                onPressed: texts.contains('') ? null : inputs._addBlank,
              ),
            ),
        ],
      );
    },
  );

  Widget _row(
    BuildContext context,
    AppLocalizations l10n,
    int i,
    _Field field,
    ShortAnswerProblem? problem,
    List<String> texts,
  ) {
    final text = texts[i];
    // While "1," or a writing on its way to another is typed, wait.
    final typing =
        field.focus.hasFocus &&
        !showMissing &&
        (problem == ShortAnswerProblem.repeated || isShortAnswerStart(text));
    final message = switch (problem) {
      _ when typing => null,
      ShortAnswerProblem.notFillable => l10n.shortAnswerInvalid,
      ShortAnswerProblem.repeated => l10n.shortAnswerRepeated,
      null when showMissing && i == 0 && texts.every((t) => t.isEmpty) =>
        l10n.questionEditorMissingField,
      null => null,
    };
    final spacing = BodeSpacing.of(context);
    final border = message == null
        ? null
        : OutlineInputBorder(
            borderRadius: BorderRadius.circular(spacing.radiusControl),
            borderSide: BorderSide(
              color: BodeColorTokens.of(context).review,
              width: 2,
            ),
          );
    return Semantics(
      label: l10n.shortAnswerField(i + 1),
      child: TextField(
        key: Key('shortAnswer$i'),
        controller: field.text,
        focusNode: field.focus,
        readOnly: readOnly,
        keyboardType: const TextInputType.numberWithOptions(
          signed: true,
          decimal: true,
        ),
        textInputAction: TextInputAction.done,
        inputFormatters: const [ShortAnswerFormatter()],
        style: Theme.of(context).textTheme.bodyLarge,
        onChanged: (_) => onChanged(inputs.texts),
        decoration: InputDecoration(
          hintText: l10n.shortAnswerHint,
          error: message == null ? null : FieldWarning(message),
          errorBorder: border,
          focusedErrorBorder: border,
          suffixIcon: readOnly || texts.length == 1
              ? null
              : IconButton(
                  key: Key('shortAnswerRemove$i'),
                  tooltip: l10n.shortAnswerRemove(i + 1),
                  icon: const Icon(Icons.close),
                  onPressed: () {
                    inputs._remove(field);
                    onChanged(inputs.texts);
                  },
                ),
        ),
      ),
    );
  }
}
