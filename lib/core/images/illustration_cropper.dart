import 'dart:io';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:path_provider/path_provider.dart';

import 'illustration_codec.dart';

/// Labels and colours of the crop screen. The screen that opens it fills
/// them from l10n and the theme, so the native screen matches the app.
@immutable
class IllustrationCropStyle {
  const IllustrationCropStyle({
    required this.title,
    required this.doneLabel,
    required this.cancelLabel,
    required this.colors,
  });

  final String title;
  final String doneLabel;
  final String cancelLabel;
  final ColorScheme colors;
}

/// Crop screen shown after a picture is taken or chosen (US-12 journey 2).
/// Screens use this, never the plugin, so widget tests can stand in for it.
abstract interface class IllustrationCropper {
  /// The cropped picture, or null when the crop screen was cancelled.
  /// The result is not compressed yet: it still goes through the codec.
  Future<Uint8List?> crop(Uint8List bytes, IllustrationCropStyle style);
}

/// Opens the native crop screen with the picture at [sourcePath]; returns
/// the path of the cropped file, or null when cancelled.
typedef CropImageFile = Future<String?> Function(
  String sourcePath,
  List<PlatformUiSettings> ui,
);

/// [IllustrationCropper] on a phone, through `image_cropper` (uCrop on
/// Android, TOCropViewController on iOS). Runs on the device, offline.
class DeviceIllustrationCropper implements IllustrationCropper {
  DeviceIllustrationCropper({
    CropImageFile? cropImage,
    Future<Directory> Function()? temporaryDirectory,
  }) : _cropImage = cropImage ?? _defaultCrop,
       _temporaryDirectory = temporaryDirectory ?? getTemporaryDirectory;

  final CropImageFile _cropImage;
  final Future<Directory> Function() _temporaryDirectory;

  static Future<String?> _defaultCrop(
    String sourcePath,
    List<PlatformUiSettings> ui,
  ) async {
    final file = await ImageCropper().cropImage(
      sourcePath: sourcePath,
      // The codec still enforces the limits (US-12-AC1); this only keeps
      // the file it decodes small.
      maxWidth: maxIllustrationEdge,
      maxHeight: maxIllustrationEdge,
      compressQuality: 95,
      uiSettings: ui,
    );
    return file?.path;
  }

  /// Settings of the native crop screens. Only controls without built-in
  /// English labels are shown: uCrop's bottom tabs ("Original", "Rotate",
  /// "Scale") and the iOS ratio picker are hidden; the frame stays free.
  static List<PlatformUiSettings> uiSettings(IllustrationCropStyle style) {
    final colors = style.colors;
    return [
      AndroidUiSettings(
        toolbarTitle: style.title,
        toolbarColor: colors.surface,
        toolbarWidgetColor: colors.onSurface,
        statusBarLight: colors.brightness == Brightness.light,
        navBarLight: colors.brightness == Brightness.light,
        backgroundColor: colors.surfaceContainerHighest,
        activeControlsWidgetColor: colors.primary,
        cropFrameColor: colors.primary,
        cropGridColor: colors.outlineVariant,
        dimmedLayerColor: colors.scrim.withValues(alpha: 0.6),
        hideBottomControls: true,
        lockAspectRatio: false,
        freeStyleCropEnabled: true,
        initAspectRatio: CropAspectRatioPreset.original,
      ),
      IOSUiSettings(
        title: style.title,
        doneButtonTitle: style.doneLabel,
        cancelButtonTitle: style.cancelLabel,
        aspectRatioPickerButtonHidden: true,
        aspectRatioLockEnabled: false,
        resetAspectRatioEnabled: true,
      ),
    ];
  }

  @override
  Future<Uint8List?> crop(Uint8List bytes, IllustrationCropStyle style) async {
    final folder = await _temporaryDirectory();
    final source = File(
      '${folder.path}/crop-${DateTime.now().microsecondsSinceEpoch}.jpg',
    );
    String? croppedPath;
    try {
      await source.writeAsBytes(bytes, flush: true);
      croppedPath = await _cropImage(source.path, uiSettings(style));
      if (croppedPath == null) return null;
      return await File(croppedPath).readAsBytes();
    } finally {
      // Pictures of questions never stay outside the app folder.
      await _deleteQuietly(source);
      if (croppedPath != null) await _deleteQuietly(File(croppedPath));
    }
  }

  static Future<void> _deleteQuietly(File file) async {
    try {
      if (await file.exists()) await file.delete();
    } on FileSystemException {
      // Already gone; the cache folder is the system's to clear.
    }
  }
}
