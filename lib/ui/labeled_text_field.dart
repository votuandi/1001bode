import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';
import '../l10n/app_localizations.dart';

/// Text field with its label above the box and the error right below it
/// (DS-03). The error always carries an icon, not only a color.
class LabeledTextField extends StatelessWidget {
  const LabeledTextField({
    super.key,
    required this.label,
    this.isRequired = false,
    this.controller,
    this.hintText,
    this.helperText,
    this.errorText,
    this.enabled = true,
    this.maxLines = 1,
    this.maxLength,
    this.keyboardType,
    this.textInputAction,
    this.onChanged,
    this.autofocus = false,
    this.inputFormatters,
    this.textAlign = TextAlign.start,
    this.style,
    this.prefixIcon,
    this.suffixIcon,
  });

  final String label;
  final bool isRequired;
  final TextEditingController? controller;
  final String? hintText;
  final String? helperText;
  final String? errorText;
  final bool enabled;
  final int? maxLines;
  final int? maxLength;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final bool autofocus;
  final List<TextInputFormatter>? inputFormatters;
  final TextAlign textAlign;

  /// Text style of the value; defaults to `bodyLarge`.
  final TextStyle? style;
  final Widget? prefixIcon;
  final Widget? suffixIcon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = BodeSpacing.of(context);
    final error = errorText;
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        FieldLabel(label: label, isRequired: isRequired),
        SizedBox(height: spacing.xs),
        Semantics(
          label: isRequired ? l10n.fieldRequiredSemantics(label) : label,
          child: TextField(
            controller: controller,
            enabled: enabled,
            maxLines: maxLines,
            maxLength: maxLength,
            keyboardType: keyboardType,
            textInputAction: textInputAction,
            onChanged: onChanged,
            autofocus: autofocus,
            inputFormatters: inputFormatters,
            textAlign: textAlign,
            style: style ?? theme.textTheme.bodyLarge,
            decoration: InputDecoration(
              prefixIcon: prefixIcon,
              suffixIcon: suffixIcon,
              hintText: hintText,
              hintMaxLines: 5,
              helperText: error == null ? helperText : null,
              helperMaxLines: 3,
              error: error == null ? null : FieldError(error),
            ),
          ),
        ),
      ],
    );
  }
}

/// Label above a form field: semibold, with a red star when required. The
/// field itself carries the label for screen readers, so this one is hidden
/// from them.
class FieldLabel extends StatelessWidget {
  const FieldLabel({super.key, required this.label, this.isRequired = false});

  final String label;
  final bool isRequired;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = BodeColorTokens.of(context);
    return ExcludeSemantics(
      child: Text.rich(
        TextSpan(
          text: label,
          children: [
            if (isRequired)
              TextSpan(
                text: ' *',
                style: TextStyle(color: tokens.wrong),
              ),
          ],
        ),
        style: theme.textTheme.titleSmall!.copyWith(color: tokens.text),
      ),
    );
  }
}

/// Error line under a field (DS-03): an icon and the message, so the error is
/// never shown by color alone.
class FieldError extends StatelessWidget {
  const FieldError(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          Icons.error_outline,
          size: spacing.md + spacing.xxs / 2,
          color: tokens.wrong,
        ),
        SizedBox(width: spacing.xxs + 2),
        Expanded(
          child: Text(message, style: theme.inputDecorationTheme.errorStyle),
        ),
      ],
    );
  }
}
