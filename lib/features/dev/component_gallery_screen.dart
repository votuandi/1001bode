import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/app_button.dart';
import '../../ui/app_card.dart';
import '../../ui/app_top_bar.dart';
import '../../ui/confirm_dialog.dart';
import '../../ui/empty_state.dart';
import '../../ui/labeled_text_field.dart';
import '../../ui/undo_snack_bar.dart';

/// Brightness the gallery previews its components on.
enum GalleryBackground { light, dark }

/// Dev screen listing every shared component (`lib/ui/`) on a light or a dark
/// background, independent of the system setting.
class ComponentGalleryScreen extends StatefulWidget {
  const ComponentGalleryScreen({super.key});

  @override
  State<ComponentGalleryScreen> createState() => _ComponentGalleryScreenState();
}

class _ComponentGalleryScreenState extends State<ComponentGalleryScreen> {
  GalleryBackground _background = GalleryBackground.light;

  @override
  Widget build(BuildContext context) {
    final brightness = _background == GalleryBackground.dark
        ? Brightness.dark
        : Brightness.light;
    return Theme(
      data: buildBodeTheme(brightness: brightness),
      child: ScaffoldMessenger(
        child: _GalleryBody(
          background: _background,
          onBackgroundChanged: (value) => setState(() => _background = value),
        ),
      ),
    );
  }
}

class _GalleryBody extends StatefulWidget {
  const _GalleryBody({
    required this.background,
    required this.onBackgroundChanged,
  });

  final GalleryBackground background;
  final ValueChanged<GalleryBackground> onBackgroundChanged;

  @override
  State<_GalleryBody> createState() => _GalleryBodyState();
}

class _GalleryBodyState extends State<_GalleryBody> {
  String? _feedbackResult;

  Future<void> _openDialog(AppLocalizations l10n) async {
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.galleryDialogTitle,
      message: l10n.galleryDialogMessage,
      confirmLabel: l10n.galleryDialogConfirm,
      icon: Icons.delete_outline,
      destructive: true,
    );
    if (!mounted) return;
    setState(() {
      _feedbackResult = confirmed
          ? l10n.galleryDialogConfirmed
          : l10n.galleryDialogCancelled;
    });
  }

  void _showSnackBar(AppLocalizations l10n) {
    showUndoSnackBar(
      context,
      message: l10n.gallerySnackBarMessage,
      onUndo: () =>
          setState(() => _feedbackResult = l10n.gallerySnackBarUndone),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = BodeSpacing.of(context);
    final result = _feedbackResult;

    Widget section(String title, List<Widget> children) {
      return Padding(
        padding: EdgeInsets.only(bottom: spacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: theme.textTheme.titleMedium),
            SizedBox(height: spacing.sm),
            for (final (i, child) in children.indexed) ...[
              if (i > 0) SizedBox(height: spacing.sm),
              child,
            ],
          ],
        ),
      );
    }

    return Scaffold(
      appBar: buildAppBar(context, title: l10n.componentGalleryTitle),
      body: SingleChildScrollView(
        key: const Key('galleryScroll'),
        padding: EdgeInsets.all(spacing.screenPaddingX),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppCard(
              padding: EdgeInsets.zero,
              child: SwitchListTile(
                key: const Key('galleryDarkSwitch'),
                secondary: const Icon(Icons.dark_mode_outlined),
                title: Text(l10n.galleryDark),
                value: widget.background == GalleryBackground.dark,
                onChanged: (dark) => widget.onBackgroundChanged(
                  dark ? GalleryBackground.dark : GalleryBackground.light,
                ),
              ),
            ),
            SizedBox(height: spacing.lg),
            section(l10n.galleryButtons, [
              AppButton(
                label: l10n.galleryPrimaryButton,
                icon: Icons.edit_outlined,
                large: true,
                expand: true,
                onPressed: () {},
              ),
              AppButton(
                label: l10n.galleryAccentButton,
                icon: Icons.shuffle,
                variant: AppButtonVariant.accent,
                expand: true,
                onPressed: () {},
              ),
              AppButton(
                label: l10n.gallerySecondaryButton,
                icon: Icons.add,
                variant: AppButtonVariant.secondary,
                onPressed: () {},
              ),
              AppButton(
                label: l10n.galleryTextButton,
                variant: AppButtonVariant.text,
                onPressed: () {},
              ),
              AppButton(
                label: l10n.galleryDangerButton,
                icon: Icons.delete_outline,
                variant: AppButtonVariant.danger,
                onPressed: () {},
              ),
              AppButton(
                label: l10n.galleryLoadingButton,
                loading: true,
                onPressed: () {},
              ),
              AppButton(
                label: l10n.galleryDisabledButton,
                variant: AppButtonVariant.secondary,
                onPressed: null,
              ),
            ]),
            section(l10n.galleryCards, [
              AppCard(
                onTap: () {},
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.galleryCardTitle,
                      style: theme.textTheme.titleMedium,
                    ),
                    SizedBox(height: spacing.xxs),
                    Text(
                      l10n.galleryCardSubtitle,
                      style: theme.textTheme.bodySmall,
                    ),
                    SizedBox(height: spacing.xs),
                    Text(
                      l10n.galleryCardMeta,
                      style: theme.textTheme.labelSmall,
                    ),
                  ],
                ),
              ),
            ]),
            section(l10n.galleryInputs, [
              LabeledTextField(
                label: l10n.galleryFieldLabel,
                isRequired: true,
                hintText: l10n.galleryFieldHint,
              ),
              LabeledTextField(
                label: l10n.galleryFieldLabel,
                isRequired: true,
                errorText: l10n.galleryFieldError,
              ),
              LabeledTextField(
                label: l10n.galleryFieldCountLabel,
                helperText: l10n.galleryFieldHelper,
                keyboardType: TextInputType.number,
              ),
            ]),
            section(l10n.galleryFeedback, [
              AppButton(
                label: l10n.galleryOpenDialog,
                variant: AppButtonVariant.secondary,
                onPressed: () => _openDialog(l10n),
              ),
              AppButton(
                label: l10n.galleryShowSnackBar,
                variant: AppButtonVariant.secondary,
                onPressed: () => _showSnackBar(l10n),
              ),
              if (result != null)
                Text(result, style: theme.textTheme.bodyLarge),
            ]),
            section(l10n.galleryEmptyState, [
              AppCard(
                child: EmptyState(
                  icon: Icons.description_outlined,
                  title: l10n.examSetsEmptyTitle,
                  message: l10n.examSetsEmptyMessage,
                  action: AppButton(
                    label: l10n.galleryEmptyAction,
                    icon: Icons.add,
                    onPressed: () {},
                  ),
                  secondaryAction: AppButton(
                    label: l10n.galleryEmptySecondary,
                    variant: AppButtonVariant.text,
                    onPressed: () {},
                  ),
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }
}
