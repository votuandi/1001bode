import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';

/// Shared card (radius 16, thin border, no heavy shadow). Group related rows
/// inside one card instead of one card per row.
class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.child, this.onTap, this.padding});

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final spacing = BodeSpacing.of(context);
    final content = Padding(
      padding: padding ?? EdgeInsets.all(spacing.md),
      child: child,
    );
    return Card(
      clipBehavior: Clip.antiAlias,
      child: onTap == null ? content : InkWell(onTap: onTap, child: content),
    );
  }
}
