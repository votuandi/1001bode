import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/tag.dart';

/// 12 px dot in the group colour (K07).
class TagColorDot extends StatelessWidget {
  const TagColorDot({super.key, required this.color});

  final TagColor color;

  @override
  Widget build(BuildContext context) {
    final spacing = BodeSpacing.of(context);
    return Container(
      width: spacing.sm,
      height: spacing.sm,
      decoration: BoxDecoration(
        color: BodeTagColors.of(context)[color].fg,
        shape: BoxShape.circle,
      ),
    );
  }
}

/// A tag shown in its group colour (DS-08); not tappable.
class TagChip extends StatelessWidget {
  const TagChip({super.key, required this.name, required this.color});

  final String name;
  final TagColor color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = BodeSpacing.of(context);
    final pair = BodeTagColors.of(context)[color];
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: spacing.xs,
        vertical: spacing.xxs / 2,
      ),
      decoration: BoxDecoration(
        color: pair.bg,
        borderRadius: BorderRadius.circular(spacing.radiusCard),
      ),
      child: Text(
        name,
        style: theme.textTheme.labelMedium!.copyWith(
          color: pair.fg,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// White bar with a top border holding the screen's main button (K07, K08).
class TagsBottomBar extends StatelessWidget {
  const TagsBottomBar({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final spacing = BodeSpacing.of(context);
    final tokens = BodeColorTokens.of(context);
    return Material(
      color: tokens.surface,
      child: SafeArea(
        top: false,
        child: Container(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: tokens.border)),
          ),
          padding: EdgeInsets.fromLTRB(
            spacing.screenPaddingX,
            spacing.sm,
            spacing.screenPaddingX,
            spacing.md,
          ),
          child: child,
        ),
      ),
    );
  }
}
