import 'package:flutter_math_fork/flutter_math.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/formulas.dart';
import '../../l10n/app_localizations.dart';

class FormulaTools extends StatelessWidget {
  const FormulaTools(this.controller, this.focus, this.onChanged, {super.key});
  final TextEditingController controller;
  final FocusNode focus;
  final ValueChanged<String>? onChanged;

  void _insert(String template) {
    final text = controller.text;
    final selection = controller.selection;
    final start = selection.isValid ? selection.start : text.length;
    final end = selection.isValid ? selection.end : start;
    final inside = formulaParts(text.substring(0, start)).length.isEven;
    final snippet = inside ? template : r'$' + template + r'$';
    final updated = text.replaceRange(
      start,
      end,
      snippet.replaceFirst('|', ''),
    );
    controller.value = TextEditingValue(
      text: updated,
      selection: TextSelection.collapsed(offset: start + snippet.indexOf('|')),
    );
    focus.requestFocus();
    onChanged!(updated);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final error = Text(
      l.formulaError,
      style: theme.textTheme.bodyMedium!.copyWith(
        color: theme.colorScheme.error,
      ),
    );
    final text = controller.text;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (onChanged != null)
          ListenableBuilder(
            listenable: focus,
            builder: (context, _) => !focus.hasFocus
                ? const SizedBox.shrink()
                : TextFieldTapRegion(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final (key, label, hint, template) in [
                            (
                              'Fraction',
                              l.formulaFractionSymbol,
                              l.formulaFraction,
                              r'\frac{|}{}',
                            ),
                            (
                              'Root',
                              l.formulaRootSymbol,
                              l.formulaRoot,
                              r'\sqrt{|}',
                            ),
                            (
                              'Power',
                              l.formulaPowerSymbol,
                              l.formulaPower,
                              r'^{|}',
                            ),
                            (
                              'Index',
                              l.formulaIndexSymbol,
                              l.formulaIndex,
                              r'_{|}',
                            ),
                            (
                              'Degree',
                              l.formulaDegreeSymbol,
                              l.formulaDegree,
                              r'^\circ|',
                            ),
                            ('Pi', l.formulaPiSymbol, l.formulaPi, r'\pi|'),
                            (
                              'Vector',
                              l.formulaVectorSymbol,
                              l.formulaVector,
                              r'\vec{|}',
                            ),
                          ])
                            Tooltip(
                              message: hint,
                              child: TextButton(
                                key: Key('formula$key'),
                                onPressed: () => _insert(template),
                                child: Text(label),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
          ),
        if (text.contains(r'$'))
          if (!validFormulas(text))
            error
          else
            Text.rich(
              key: const Key('formulaPreview'),
              TextSpan(
                children: [
                  for (final (index, part) in formulaParts(text).indexed)
                    if (index.isEven)
                      TextSpan(text: part)
                    else
                      WidgetSpan(
                        alignment: PlaceholderAlignment.middle,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Math.tex(
                            part,
                            textStyle: theme.textTheme.bodyLarge,
                            onErrorFallback: (_) => error,
                          ),
                        ),
                      ),
                ],
              ),
            ),
      ],
    );
  }
}
