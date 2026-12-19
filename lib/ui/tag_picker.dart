import 'dart:ui' show PathMetric;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../app/router.dart';
import '../app/theme.dart';
import '../data/providers.dart';
import '../data/repositories/tag_repository.dart';
import '../domain/export_file_name.dart' show foldVietnamese;
import '../domain/tag.dart';
import '../domain/tag_selection.dart';
import '../l10n/app_localizations.dart';

export '../domain/tag_selection.dart' show TagPickerResult;

/// Opens the "Gắn tag" sheet (K04) for one bank question, several bank
/// questions or an exam set (US-47).
///
/// [itemTagIds] holds the current tag ids of each item being tagged: one
/// set for a single question or exam set, one set per question when tagging
/// several. Only groups used for [target] are shown, in the order set in
/// "Nhóm tag và tag". Returns what to change when the teacher taps "Xong",
/// or null when the sheet is closed another way (nothing is saved). Tags
/// created from the search box are saved at once.
Future<TagPickerResult?> showTagPicker(
  BuildContext context, {
  required TagTarget target,
  required List<Set<String>> itemTagIds,
}) => showModalBottomSheet<TagPickerResult>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  builder: (context) => TagPicker(target: target, itemTagIds: itemTagIds),
);

/// Content of the tag picker sheet; see [showTagPicker].
class TagPicker extends ConsumerStatefulWidget {
  const TagPicker({super.key, required this.target, required this.itemTagIds});

  final TagTarget target;
  final List<Set<String>> itemTagIds;

  @override
  ConsumerState<TagPicker> createState() => _TagPickerState();
}

class _TagPickerState extends ConsumerState<TagPicker> {
  late var _selection = TagSelection.fromItems(widget.itemTagIds);
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool _inScope(TagGroup group) => switch (widget.target) {
    TagTarget.bankQuestion => group.forQuestions,
    TagTarget.examSet => group.forExamSets,
  };

  void _toggle(TagGroupWithTags group, String tagId) =>
      setState(() => _selection = _selection.toggle(group, tagId));

  void _openManagement() {
    final router = GoRouter.of(context);
    Navigator.of(context).pop();
    router.push(AppRoutes.tagGroups);
  }

  /// Asks which group gets the tag named [name], creates it there (or picks
  /// the group's tag of that name) and selects it.
  Future<void> _create(List<TagGroupWithTags> groups, String name) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final group = await showDialog<TagGroupWithTags>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(l10n.tagPickerChooseGroup(name)),
        children: [
          for (final g in groups)
            SimpleDialogOption(
              key: ValueKey('tagPickerCreateIn-${g.group.id}'),
              onPressed: () => Navigator.of(context).pop(g),
              child: Row(
                children: [
                  _GroupDot(color: g.group.color),
                  SizedBox(width: BodeSpacing.of(context).xs),
                  Expanded(child: Text(g.group.name)),
                ],
              ),
            ),
        ],
      ),
    );
    if (group == null || !mounted) return;
    final existing = group.tags
        .where((t) => tagNameKey(t.name) == tagNameKey(name))
        .firstOrNull;
    if (existing != null) {
      if (_selection.markOf(existing.id) != TagMark.all) {
        _toggle(group, existing.id);
      }
      _search.clear();
      return;
    }
    try {
      final tag = await ref
          .read(tagRepositoryProvider)
          .createTag(group.group.id, name);
      if (!mounted) return;
      _toggle(TagGroupWithTags(group.group, [...group.tags, tag]), tag.id);
      _search.clear();
    } on TagLimitException {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.tagLimitReached(maxTagsPerGroup))),
      );
    } on Exception {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.tagPickerCreateFailed)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = BodeSpacing.of(context);
    final tokens = BodeColorTokens.of(context);
    final groups = ref.watch(tagGroupsProvider);

    final body = switch (groups) {
      AsyncData(:final value) => _groupList(
        context,
        value.where((g) => _inScope(g.group)).toList(),
      ),
      AsyncError() => [
        Text(
          l10n.tagGroupsLoadFailed,
          style: theme.textTheme.bodyMedium!.copyWith(color: tokens.textMuted),
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton(
            onPressed: () => ref.invalidate(tagGroupsProvider),
            child: Text(l10n.tagGroupsRetry),
          ),
        ),
      ],
      _ => [const Center(child: CircularProgressIndicator())],
    };

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: spacing.md),
            child: OverflowBar(
              alignment: MainAxisAlignment.spaceBetween,
              overflowAlignment: OverflowBarAlignment.start,
              children: [
                Text(l10n.tagPickerTitle, style: theme.textTheme.titleLarge),
                TextButton(
                  key: const Key('tagPickerManage'),
                  onPressed: _openManagement,
                  child: Text(l10n.tagPickerManage),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              spacing.md,
              spacing.xs,
              spacing.md,
              spacing.sm,
            ),
            child: TextField(
              key: const Key('tagPickerSearch'),
              controller: _search,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: l10n.tagPickerSearchHint,
                hintMaxLines: 2,
                prefixIcon: const Icon(Icons.search),
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: EdgeInsets.symmetric(horizontal: spacing.md),
              children: body,
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              spacing.md,
              spacing.sm,
              spacing.md,
              spacing.md,
            ),
            child: FilledButton(
              key: const Key('tagPickerDone'),
              style: FilledButton.styleFrom(
                minimumSize: Size.fromHeight(spacing.buttonHeightLarge),
              ),
              onPressed: () => Navigator.of(context).pop(_selection.result),
              child: Text(l10n.tagPickerDone(_selection.count)),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _groupList(BuildContext context, List<TagGroupWithTags> all) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = BodeSpacing.of(context);
    final tokens = BodeColorTokens.of(context);
    final muted = theme.textTheme.bodyMedium!.copyWith(color: tokens.textMuted);
    if (all.isEmpty) return [Text(l10n.tagPickerEmpty, style: muted)];

    final query = _search.text.trim();
    final needle = foldVietnamese(query).toLowerCase();
    final shown = [
      for (final g in all)
        TagGroupWithTags(g.group, [
          for (final t in g.tags)
            if (foldVietnamese(t.name).toLowerCase().contains(needle)) t,
        ]),
    ].where((g) => query.isEmpty || g.tags.isNotEmpty).toList();
    final exists = all.any(
      (g) => g.tags.any((t) => tagNameKey(t.name) == tagNameKey(query)),
    );

    return [
      if (query.isNotEmpty && !exists)
        Padding(
          padding: EdgeInsets.only(bottom: spacing.sm),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              key: const Key('tagPickerCreate'),
              onPressed: () => _create(all, query),
              icon: const Icon(Icons.add),
              label: Text(l10n.tagPickerCreate(query)),
            ),
          ),
        ),
      if (query.isNotEmpty && shown.isEmpty && exists)
        Text(l10n.tagPickerNoMatch, style: muted),
      for (final (i, g) in shown.indexed) ...[
        if (i > 0) SizedBox(height: spacing.md),
        _GroupSection(
          group: g,
          // Toggling uses the whole group so a radio clears hidden tags too.
          fullGroup: all.firstWhere((a) => a.group.id == g.group.id),
          selection: _selection,
          onToggle: _toggle,
        ),
      ],
    ];
  }
}

class _GroupSection extends StatelessWidget {
  const _GroupSection({
    required this.group,
    required this.fullGroup,
    required this.selection,
    required this.onToggle,
  });

  final TagGroupWithTags group;
  final TagGroupWithTags fullGroup;
  final TagSelection selection;
  final void Function(TagGroupWithTags group, String tagId) onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = BodeSpacing.of(context);
    final tokens = BodeColorTokens.of(context);
    return Column(
      key: ValueKey('tagPickerGroup-${group.group.id}'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _GroupDot(color: group.group.color),
            SizedBox(width: spacing.xs),
            Expanded(
              child: Text(
                group.group.name,
                style: theme.textTheme.titleSmall!.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(
              group.group.singleSelect
                  ? l10n.tagPickerSingle
                  : l10n.tagPickerMultiple,
              style: theme.textTheme.labelSmall!.copyWith(
                color: tokens.textMuted,
              ),
            ),
          ],
        ),
        SizedBox(height: spacing.xs),
        Wrap(
          spacing: spacing.xs,
          runSpacing: spacing.xs,
          children: [
            for (final tag in group.tags)
              _PickerChip(
                tag: tag,
                color: group.group.color,
                mark: selection.markOf(tag.id),
                onTap: () => onToggle(fullGroup, tag.id),
              ),
          ],
        ),
      ],
    );
  }
}

class _GroupDot extends StatelessWidget {
  const _GroupDot({required this.color});

  final TagColor color;

  @override
  Widget build(BuildContext context) {
    final size = BodeSpacing.of(context).sm;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: BodeTagColors.of(context)[color].fg,
        shape: BoxShape.circle,
      ),
    );
  }
}

/// A tag in the picker (DS-08): outline and colour dot when off, solid with
/// a check when on every item, tinted with a dashed outline and a dash when
/// on only some items.
class _PickerChip extends StatelessWidget {
  const _PickerChip({
    required this.tag,
    required this.color,
    required this.mark,
    required this.onTap,
  });

  final Tag tag;
  final TagColor color;
  final TagMark mark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = BodeSpacing.of(context);
    final tokens = BodeColorTokens.of(context);
    final pair = BodeTagColors.of(context)[color];
    final selected = mark == TagMark.all;
    final side = BorderSide(
      color: mark == TagMark.none ? tokens.inputBorder : pair.fg,
      width: 1.5,
    );
    return Semantics(
      label: switch (mark) {
        TagMark.none => tag.name,
        TagMark.partial => l10n.tagPickerPartial(tag.name),
        TagMark.all => l10n.tagPickerSelected(tag.name),
      },
      excludeSemantics: true,
      button: true,
      selected: selected,
      onTap: onTap,
      child: FilterChip(
        key: ValueKey('tagPickerChip-${tag.id}'),
        label: Text(tag.name),
        selected: selected,
        onSelected: (_) => onTap(),
        showCheckmark: true,
        checkmarkColor: tokens.surface,
        selectedColor: pair.fg,
        backgroundColor: mark == TagMark.partial ? pair.bg : tokens.surface,
        avatar: switch (mark) {
          TagMark.none => _ChipDot(color: pair.fg),
          TagMark.partial => Icon(Icons.remove, color: pair.fg),
          TagMark.all => null,
        },
        labelStyle: theme.textTheme.labelLarge!.copyWith(
          color: selected ? tokens.surface : tokens.text,
          fontWeight: mark == TagMark.none ? FontWeight.w500 : FontWeight.w600,
        ),
        side: side,
        shape: mark == TagMark.partial
            ? DashedStadiumBorder(side: side)
            : StadiumBorder(side: side),
        padding: EdgeInsets.symmetric(horizontal: spacing.xxs),
      ),
    );
  }
}

class _ChipDot extends StatelessWidget {
  const _ChipDot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    final size = BodeSpacing.of(context).xs;
    return Center(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    );
  }
}

/// A [StadiumBorder] drawn as a dashed line: the "một phần" tag (US-47-AC3).
class DashedStadiumBorder extends OutlinedBorder {
  const DashedStadiumBorder({super.side, this.dash = 4, this.gap = 3});

  final double dash;
  final double gap;

  StadiumBorder get _solid => StadiumBorder(side: side);

  @override
  DashedStadiumBorder copyWith({BorderSide? side}) =>
      DashedStadiumBorder(side: side ?? this.side, dash: dash, gap: gap);

  @override
  EdgeInsetsGeometry get dimensions => _solid.dimensions;

  @override
  ShapeBorder scale(double t) =>
      DashedStadiumBorder(side: side.scale(t), dash: dash * t, gap: gap * t);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      _solid.getInnerPath(rect, textDirection: textDirection);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      _solid.getOuterPath(rect, textDirection: textDirection);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none || side.width == 0) return;
    final inset = rect.deflate(side.width / 2);
    final outline = Path()
      ..addRRect(
        RRect.fromRectAndRadius(inset, Radius.circular(inset.shortestSide / 2)),
      );
    final dashed = Path();
    for (final PathMetric metric in outline.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += dash + gap) {
        dashed.addPath(metric.extractPath(d, d + dash), Offset.zero);
      }
    }
    canvas.drawPath(
      dashed,
      Paint()
        ..color = side.color
        ..strokeWidth = side.width
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is DashedStadiumBorder &&
      other.side == side &&
      other.dash == dash &&
      other.gap == gap;

  @override
  int get hashCode => Object.hash(side, dash, gap);
}
