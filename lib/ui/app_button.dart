import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';

/// Visual role of an [AppButton] (DS-02).
enum AppButtonVariant {
  /// Filled blue: one per screen (save, continue, create file).
  primary,

  /// Filled yellow: signature actions (shuffle, open camera, upgrade).
  accent,

  /// Outlined: second action next to the primary one.
  secondary,

  /// Text only: light choices (skip, see more).
  text,

  /// Filled red: delete or replace data; always behind a confirm dialog.
  danger,
}

/// Shared button built on Material 3 buttons, styled from the theme.
///
/// Minimum size 48 × 48 (`size.buttonHeight`); the label wraps instead of
/// being cut at large system text sizes.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.loading = false,
    this.large = false,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;

  /// Shows a progress indicator and disables the button.
  final bool loading;

  /// 52 px tall (`size.buttonHeightLarge`).
  final bool large;

  /// Takes the full available width.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    final height = large ? spacing.buttonHeightLarge : spacing.buttonHeight;

    final ButtonStyle? style = switch (variant) {
      AppButtonVariant.accent => FilledButton.styleFrom(
        backgroundColor: tokens.accent,
        foregroundColor: tokens.onAccent,
      ),
      AppButtonVariant.danger => FilledButton.styleFrom(
        backgroundColor: theme.colorScheme.error,
        foregroundColor: theme.colorScheme.onError,
      ),
      _ => null,
    };
    final sized = (style ?? const ButtonStyle()).copyWith(
      minimumSize: WidgetStatePropertyAll(Size(height, height)),
    );

    final enabledCallback = loading ? null : onPressed;
    final Widget leading = loading
        ? SizedBox.square(
            dimension: spacing.md + spacing.xxs,
            child: const CircularProgressIndicator(strokeWidth: 2),
          )
        : Icon(icon);
    final hasLeading = loading || icon != null;
    final text = Text(label, textAlign: TextAlign.center);

    final Widget button = switch (variant) {
      AppButtonVariant.primary ||
      AppButtonVariant.accent ||
      AppButtonVariant.danger =>
        hasLeading
            ? FilledButton.icon(
                onPressed: enabledCallback,
                style: sized,
                icon: leading,
                label: text,
              )
            : FilledButton(
                onPressed: enabledCallback,
                style: sized,
                child: text,
              ),
      AppButtonVariant.secondary =>
        hasLeading
            ? OutlinedButton.icon(
                onPressed: enabledCallback,
                style: sized,
                icon: leading,
                label: text,
              )
            : OutlinedButton(
                onPressed: enabledCallback,
                style: sized,
                child: text,
              ),
      AppButtonVariant.text =>
        hasLeading
            ? TextButton.icon(
                onPressed: enabledCallback,
                style: sized,
                icon: leading,
                label: text,
              )
            : TextButton(onPressed: enabledCallback, style: sized, child: text),
    };

    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}
