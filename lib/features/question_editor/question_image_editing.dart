import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/images/illustration_cropper.dart';
import '../../core/images/illustration_picker.dart';
import '../../data/providers.dart';
import '../../domain/question.dart';
import '../../domain/question_draft.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/confirm_dialog.dart';
import '../../ui/undo_snack_bar.dart';
import 'illustration_widgets.dart';

/// Adding, replacing, viewing and removing the pictures of a question draft
/// (US-12), shared by the exam set editor (S04) and the bank editor (K03).
///
/// The host keeps the draft and saves it; pictures taken out of the draft
/// collect in [droppedImages] until the host has saved and can delete the
/// files nothing uses any more.
mixin QuestionImageEditing<T extends ConsumerStatefulWidget>
    on ConsumerState<T> {
  /// The draft being edited.
  QuestionDraft get imageDraft;

  /// No picture may change (a locked exam set).
  bool get imagesLocked => false;

  /// Applies an edit of the draft (the host's usual edit path).
  void applyImageEdit(QuestionDraft next);

  /// Pictures replaced or removed since the last save.
  final droppedImages = <String>{};

  /// A picture is being picked or compressed.
  var imageBusy = false;

  String? _imageOf(int? option) =>
      option == null ? imageDraft.imagePath : imageDraft.optionImages[option];

  void _setImage(int? option, String? path) {
    if (imagesLocked) return;
    final old = _imageOf(option);
    if (old != null) droppedImages.add(old);
    applyImageEdit(
      option == null
          ? imageDraft.withImage(path)
          : imageDraft.withOptionImage(option, path),
    );
  }

  /// "Ảnh minh hoạ" sheet for the question ([option] null) or an answer.
  Future<void> changeImage(int? option, {bool allowRemove = true}) async {
    if (imagesLocked || imageBusy) return;
    final choice = await showIllustrationSheet(
      context,
      canRemove: allowRemove && _imageOf(option) != null,
    );
    if (choice == null || !mounted) return;
    switch (choice) {
      case IllustrationChoice.remove:
        _setImage(option, null);
      case IllustrationChoice.camera:
        await _pickImage(option, IllustrationSource.camera);
      case IllustrationChoice.gallery:
        await _pickImage(option, IllustrationSource.gallery);
    }
  }

  /// Opens the camera or library (the permission is asked only now, US-12-
  /// AC2), then the crop screen; "Xong" compresses the cropped picture into
  /// the app folder and shows it, cancelling keeps the old one.
  Future<void> _pickImage(int? option, IllustrationSource source) async {
    final l10n = AppLocalizations.of(context)!;
    final cropStyle = IllustrationCropStyle(
      title: l10n.illustrationCropTitle,
      doneLabel: l10n.illustrationCropDone,
      cancelLabel: l10n.actionCancel,
      colors: Theme.of(context).colorScheme,
    );
    final picker = ref.read(illustrationPickerProvider);
    final cropper = ref.read(illustrationCropperProvider);
    final store = ref.read(questionImageStoreProvider);
    setState(() => imageBusy = true);
    try {
      final result = await picker.pick(source);
      if (!mounted) return;
      switch (result) {
        case IllustrationCancelled():
          return;
        case IllustrationAccessDenied():
          await _explainDenied(picker, source);
        case IllustrationPicked(:final bytes):
          // A set locked meanwhile never opens the crop screen.
          if (imagesLocked) return;
          final cropped = await cropper.crop(bytes, cropStyle);
          if (cropped == null || !mounted) return;
          final path = await store.importImage(cropped);
          if (!mounted || imagesLocked) {
            await store.deleteUnused([path]);
            return;
          }
          _setImage(option, path);
      }
    } catch (_) {
      if (mounted) showInfoSnackBar(context, l10n.illustrationFailed);
    } finally {
      if (mounted) setState(() => imageBusy = false);
    }
  }

  /// Access was refused: only the system Settings can allow it again.
  Future<void> _explainDenied(
    IllustrationPicker picker,
    IllustrationSource source,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final camera = source == IllustrationSource.camera;
    final open = await showConfirmDialog(
      context,
      title: camera
          ? l10n.illustrationCameraDeniedTitle
          : l10n.illustrationLibraryDeniedTitle,
      message: camera
          ? l10n.illustrationCameraDeniedMessage
          : l10n.illustrationLibraryDeniedMessage,
      confirmLabel: l10n.illustrationOpenSettings,
      cancelLabel: l10n.illustrationLater,
      icon: camera
          ? Icons.no_photography_outlined
          : Icons.image_not_supported_outlined,
    );
    if (open) await picker.openSettings();
  }

  /// Full-screen picture with "Thay ảnh" and "Xoá ảnh".
  Future<void> viewImage(int? option) async {
    final path = _imageOf(option);
    if (path == null) return;
    final l10n = AppLocalizations.of(context)!;
    final action = await IllustrationViewer.open(
      context,
      path: path,
      title: option == null
          ? l10n.illustrationOfQuestion
          : imageDraft.type == QuestionType.trueFalse
          ? l10n.statementImage(statementLetter(option))
          : l10n.illustrationOfOption(optionLetter(option)),
      editable: !imagesLocked,
    );
    if (!mounted) return;
    switch (action) {
      case null:
        return;
      case IllustrationViewerAction.remove:
        _setImage(option, null);
      case IllustrationViewerAction.replace:
        await changeImage(option, allowRemove: false);
    }
  }

  /// After a save: forgets [dropped] (taken from [droppedImages] before the
  /// save) and deletes their files unless [keep] or a stored row still uses
  /// them. Never throws: the start-up sweep removes what is left.
  Future<void> deleteDroppedImages(
    Set<String> dropped, {
    required Set<String> keep,
  }) async {
    droppedImages.removeAll(dropped);
    try {
      await ref
          .read(questionImageStoreProvider)
          .deleteUnused(dropped.difference(keep));
    } catch (_) {
      // The save itself worked; the start-up sweep removes the files.
    }
  }
}
