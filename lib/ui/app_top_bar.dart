import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';

/// App bar shared by every screen (DS-05).
///
/// [root] screens of a tab get the large title and no back button; other
/// screens get the back button and a smaller title. Material's AppBar cuts the
/// title to one line, so the bar measures the title and grows (more lines,
/// taller toolbar) until the whole title fits at the current system text size.
PreferredSizeWidget buildAppBar(
  BuildContext context, {
  required String title,
  bool root = false,
  List<Widget> actions = const [],
}) {
  final theme = Theme.of(context);
  final spacing = BodeSpacing.of(context);
  final textScaler = MediaQuery.textScalerOf(context);
  final style = root
      ? theme.textTheme.headlineMedium!
      : theme.textTheme.titleLarge!;

  final screenWidth = MediaQuery.sizeOf(context).width;
  final canPop =
      !root && (ModalRoute.of(context)?.impliesAppBarDismissal ?? false);
  // AppBar: leading slot 56, title spacing, 48 per action, end padding.
  final reserved =
      (canPop ? 56.0 : spacing.screenPaddingX) +
      actions.length * spacing.buttonHeight +
      spacing.screenPaddingX;
  final maxWidth = math.max(1.0, screenWidth - reserved);
  final painter = TextPainter(
    text: TextSpan(text: title, style: style),
    textDirection: Directionality.of(context),
    textScaler: textScaler,
  )..layout(maxWidth: maxWidth);
  final lines = math.max(1, painter.computeLineMetrics().length);
  final height = painter.height;
  painter.dispose();

  return AppBar(
    automaticallyImplyLeading: !root,
    toolbarHeight: math.max(spacing.appBar, height + spacing.md),
    titleSpacing: root || !canPop ? spacing.screenPaddingX : 0,
    title: Text(title, style: style, maxLines: lines, softWrap: true),
    actions: actions,
  );
}

/// App bar for the root screen of a tab: large title, no back button.
PreferredSizeWidget buildRootAppBar(
  BuildContext context, {
  required String title,
  List<Widget> actions = const [],
}) => buildAppBar(context, title: title, root: true, actions: actions);
