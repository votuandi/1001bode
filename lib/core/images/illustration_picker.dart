import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart' as permissions;

import 'illustration_codec.dart';

/// Where a question or answer illustration comes from (US-12).
enum IllustrationSource { camera, gallery }

/// Outcome of [IllustrationPicker.pick].
sealed class IllustrationPick {
  const IllustrationPick();
}

/// The bytes of the chosen photo or picture, not compressed yet.
final class IllustrationPicked extends IllustrationPick {
  const IllustrationPicked(this.bytes);

  final Uint8List bytes;
}

/// The user closed the camera or the gallery without choosing.
final class IllustrationCancelled extends IllustrationPick {
  const IllustrationCancelled();
}

/// The camera or photo access was refused (now or earlier): only the system
/// Settings can allow it again (US-12-AC2).
final class IllustrationAccessDenied extends IllustrationPick {
  const IllustrationAccessDenied(this.source);

  final IllustrationSource source;
}

/// Camera and photo library for illustrations. Screens use this, never the
/// plugins, so widget tests can stand in for the device.
abstract interface class IllustrationPicker {
  /// Asks for the permission only now, when [source] is chosen (US-12-AC2).
  Future<IllustrationPick> pick(IllustrationSource source);

  /// Opens this app's page of the system Settings.
  Future<void> openSettings();
}

/// [IllustrationPicker] on a phone, through `image_picker`.
///
/// The plugin asks for the permission itself at the moment the camera or the
/// library opens (Android only asks for the camera; its photo picker and the
/// iOS one need no permission) and reports a refusal with these codes.
class DeviceIllustrationPicker implements IllustrationPicker {
  DeviceIllustrationPicker({
    Future<XFile?> Function(ImageSource source)? pickImage,
    Future<bool> Function()? openAppSettings,
  }) : _pickImage = pickImage ?? _defaultPick,
       _openAppSettings = openAppSettings ?? permissions.openAppSettings;

  final Future<XFile?> Function(ImageSource source) _pickImage;
  final Future<bool> Function() _openAppSettings;

  static const deniedCodes = {
    'camera_access_denied',
    'camera_access_restricted',
    'photo_access_denied',
    'photo_access_restricted',
  };

  static Future<XFile?> _defaultPick(ImageSource source) =>
      ImagePicker().pickImage(
        source: source,
        // Scaled down on the device first: decoding a 12 MP photo in Dart is
        // slow. The codec still enforces the limits (US-12-AC1).
        maxWidth: maxIllustrationEdge.toDouble(),
        maxHeight: maxIllustrationEdge.toDouble(),
        requestFullMetadata: false,
      );

  @override
  Future<IllustrationPick> pick(IllustrationSource source) async {
    try {
      final file = await _pickImage(switch (source) {
        IllustrationSource.camera => ImageSource.camera,
        IllustrationSource.gallery => ImageSource.gallery,
      });
      if (file == null) return const IllustrationCancelled();
      return IllustrationPicked(await file.readAsBytes());
    } on PlatformException catch (error) {
      if (deniedCodes.contains(error.code)) {
        return IllustrationAccessDenied(source);
      }
      rethrow;
    }
  }

  @override
  Future<void> openSettings() => _openAppSettings();
}
