import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';

/// What the teacher picked in the "Ảnh minh hoạ" sheet (DS-07).
enum IllustrationChoice { camera, gallery, remove }

/// What the teacher did on the full-screen picture.
enum IllustrationViewerAction { replace, remove }

/// Bottom sheet "Ảnh minh hoạ": Chụp ảnh, Chọn từ thư viện and, when there is
/// a picture already, Xoá ảnh.
Future<IllustrationChoice?> showIllustrationSheet(
  BuildContext context, {
  bool canRemove = false,
}) => showModalBottomSheet<IllustrationChoice>(
  context: context,
  useRootNavigator: true,
  showDragHandle: true,
  useSafeArea: true,
  builder: (context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = BodeSpacing.of(context);
    final danger = theme.colorScheme.error;
    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                spacing.lg,
                0,
                spacing.lg,
                spacing.xs,
              ),
              child: Text(
                l10n.illustrationSheetTitle,
                style: theme.textTheme.titleMedium,
              ),
            ),
            ListTile(
              key: const Key('illustrationCamera'),
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(l10n.illustrationTakePhoto),
              onTap: () => Navigator.of(context).pop(IllustrationChoice.camera),
            ),
            ListTile(
              key: const Key('illustrationGallery'),
              leading: const Icon(Icons.image_outlined),
              title: Text(l10n.illustrationChooseFromLibrary),
              onTap: () =>
                  Navigator.of(context).pop(IllustrationChoice.gallery),
            ),
            if (canRemove)
              ListTile(
                key: const Key('illustrationRemove'),
                iconColor: danger,
                textColor: danger,
                leading: const Icon(Icons.delete_outline),
                title: Text(l10n.illustrationRemove),
                onTap: () =>
                    Navigator.of(context).pop(IllustrationChoice.remove),
              ),
            SizedBox(height: spacing.xs),
          ],
        ),
      ),
    );
  },
);

/// A stored illustration ([path] relative to the app folder) read from disk.
class StoredImage extends ConsumerStatefulWidget {
  const StoredImage({super.key, required this.path, this.fit = BoxFit.cover});

  final String path;
  final BoxFit fit;

  @override
  ConsumerState<StoredImage> createState() => _StoredImageState();
}

class _StoredImageState extends ConsumerState<StoredImage> {
  File? _file;

  @override
  void initState() {
    super.initState();
    _resolve();
  }

  @override
  void didUpdateWidget(StoredImage old) {
    super.didUpdateWidget(old);
    if (old.path != widget.path) _resolve();
  }

  void _resolve() {
    final path = widget.path;
    ref.read(questionImageStoreProvider).resolve(path).then((file) {
      if (mounted && widget.path == path) setState(() => _file = file);
    }, onError: (Object _) {});
  }

  @override
  Widget build(BuildContext context) {
    final tokens = BodeColorTokens.of(context);
    final file = _file;
    final placeholder = ColoredBox(
      color: tokens.primaryTint,
      child: Center(child: Icon(Icons.image_outlined, color: tokens.textMuted)),
    );
    if (file == null) return placeholder;
    return Image.file(
      file,
      fit: widget.fit,
      // A new file per picture: no stale cache after "Thay ảnh".
      gaplessPlayback: true,
      errorBuilder: (_, _, _) => ColoredBox(
        color: tokens.primaryTint,
        child: Center(
          child: Icon(Icons.broken_image_outlined, color: tokens.textMuted),
        ),
      ),
    );
  }
}

/// Small rounded picture; tapping it opens the full-screen view.
class IllustrationThumbnail extends StatelessWidget {
  const IllustrationThumbnail({
    super.key,
    required this.path,
    required this.label,
    required this.width,
    required this.height,
    required this.onTap,
  });

  final String path;
  final String label;
  final double width;
  final double height;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final spacing = BodeSpacing.of(context);
    final radius = BorderRadius.circular(spacing.radiusChip);
    return Semantics(
      label: label,
      button: true,
      excludeSemantics: true,
      child: Material(
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: width,
            height: height,
            child: StoredImage(path: path),
          ),
        ),
      ),
    );
  }
}

/// Full-screen picture with "Thay ảnh" and "Xoá ảnh" (US-12 journey step 3);
/// a locked set only shows the picture.
class IllustrationViewer extends StatelessWidget {
  const IllustrationViewer({
    super.key,
    required this.path,
    required this.title,
    this.editable = true,
  });

  final String path;
  final String title;
  final bool editable;

  /// Opens the viewer; returns what the teacher chose, if anything.
  static Future<IllustrationViewerAction?> open(
    BuildContext context, {
    required String path,
    required String title,
    bool editable = true,
  }) => Navigator.of(context).push<IllustrationViewerAction>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) =>
          IllustrationViewer(path: path, title: title, editable: editable),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = BodeSpacing.of(context);
    final tokens = BodeColorTokens.of(context);
    final danger = Theme.of(context).colorScheme.error;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: l10n.illustrationViewerClose,
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(title),
      ),
      body: SafeArea(
        child: InteractiveViewer(
          maxScale: 5,
          child: Center(
            child: StoredImage(path: path, fit: BoxFit.contain),
          ),
        ),
      ),
      bottomNavigationBar: editable
          ? Material(
              color: tokens.surface,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    spacing.screenPaddingX,
                    spacing.sm,
                    spacing.screenPaddingX,
                    spacing.md,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          key: const Key('illustrationViewerRemove'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: danger,
                          ),
                          icon: const Icon(Icons.delete_outline),
                          label: Text(l10n.illustrationRemove),
                          onPressed: () =>
                              Navigator.of(context)
                                  .pop(IllustrationViewerAction.remove),
                        ),
                      ),
                      SizedBox(width: spacing.sm),
                      Expanded(
                        child: FilledButton.icon(
                          key: const Key('illustrationViewerReplace'),
                          icon: const Icon(Icons.swap_horiz),
                          label: Text(l10n.illustrationReplace),
                          onPressed: () =>
                              Navigator.of(context)
                                  .pop(IllustrationViewerAction.replace),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          : null,
    );
  }
}
