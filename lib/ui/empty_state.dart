import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';

/// Empty state (DS-04): icon, title, one-line explanation and up to two
/// actions. Scrolls instead of overflowing at large text sizes.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
    this.secondaryAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;
  final Widget? secondaryAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    final primaryAction = action;
    final secondary = secondaryAction;

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 88,
          height: 88,
          decoration: BoxDecoration(
            color: tokens.primaryTint,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 40, color: tokens.primary),
        ),
        SizedBox(height: spacing.lg),
        Text(
          title,
          style: theme.textTheme.titleLarge,
          textAlign: TextAlign.center,
        ),
        SizedBox(height: spacing.xs),
        Text(
          message,
          style: theme.textTheme.bodyLarge!.copyWith(color: tokens.textMuted),
          textAlign: TextAlign.center,
        ),
        if (primaryAction != null) ...[
          SizedBox(height: spacing.lg),
          primaryAction,
        ],
        if (secondary != null) ...[SizedBox(height: spacing.xs), secondary],
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (!constraints.hasBoundedHeight) {
          return Padding(
            padding: EdgeInsets.all(spacing.lg),
            child: Center(child: content),
          );
        }
        return SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: spacing.lg,
            vertical: spacing.xl,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: (constraints.maxHeight - 2 * spacing.xl).clamp(
                0,
                double.infinity,
              ),
            ),
            child: Center(child: content),
          ),
        );
      },
    );
  }
}
