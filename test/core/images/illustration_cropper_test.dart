import 'dart:io';
import 'dart:typed_data';

import 'package:bode1001/core/images/illustration_cropper.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_cropper/image_cropper.dart';

void main() {
  late Directory temp;
  final colors = ColorScheme.fromSeed(seedColor: const Color(0xFF1F6FEB));
  final style = IllustrationCropStyle(
    title: 'Cắt ảnh',
    doneLabel: 'Xong',
    cancelLabel: 'Huỷ',
    colors: colors,
  );

  setUp(() async => temp = await Directory.systemTemp.createTemp('crop'));
  tearDown(() => temp.delete(recursive: true));

  test('S2-1-AC1 the picture reaches the crop screen as a file and the cropped '
      'file comes back as bytes; no temporary file is left', () async {
    var source = '';
    final cropper = DeviceIllustrationCropper(
      temporaryDirectory: () async => temp,
      cropImage: (sourcePath, ui) async {
        source = sourcePath;
        expect(await File(sourcePath).readAsBytes(), [1, 2, 3]);
        final out = File('${temp.path}/out.jpg');
        await out.writeAsBytes([7, 8]);
        return out.path;
      },
    );

    final result = await cropper.crop(Uint8List.fromList([1, 2, 3]), style);

    expect(result, [7, 8]);
    expect(File(source).existsSync(), isFalse);
    expect(temp.listSync(), isEmpty);
  });

  test('S2-1-AC1 cancelling the crop returns null and cleans up', () async {
    final cropper = DeviceIllustrationCropper(
      temporaryDirectory: () async => temp,
      cropImage: (sourcePath, ui) async => null,
    );

    expect(await cropper.crop(Uint8List.fromList([1]), style), isNull);
    expect(temp.listSync(), isEmpty);
  });

  test('a plugin error is not hidden, and the temporary file is removed', () {
    final cropper = DeviceIllustrationCropper(
      temporaryDirectory: () async => temp,
      cropImage: (sourcePath, ui) async => throw StateError('crop failed'),
    );

    expect(
      cropper.crop(Uint8List.fromList([1]), style),
      throwsA(isA<StateError>()),
    );
    addTearDown(() => expect(temp.listSync(), isEmpty));
  });

  test('S2-1-AC3 Android and iOS labels come from the style, colours from the '
      'theme; only controls without English labels are shown', () {
    final [android as AndroidUiSettings, ios as IOSUiSettings] =
        DeviceIllustrationCropper.uiSettings(style);

    expect(android.toolbarTitle, 'Cắt ảnh');
    expect(android.toolbarColor, colors.surface);
    expect(android.toolbarWidgetColor, colors.onSurface);
    expect(android.activeControlsWidgetColor, colors.primary);
    expect(android.cropFrameColor, colors.primary);
    expect(android.backgroundColor, colors.surfaceContainerHighest);
    expect(android.statusBarLight, isTrue);
    // uCrop's bottom tabs ("Original", "Rotate", "Scale") are English.
    expect(android.hideBottomControls, isTrue);
    expect(android.lockAspectRatio, isFalse);
    expect(android.freeStyleCropEnabled, isTrue);

    expect(ios.title, 'Cắt ảnh');
    expect(ios.doneButtonTitle, 'Xong');
    expect(ios.cancelButtonTitle, 'Huỷ');
    expect(ios.aspectRatioPickerButtonHidden, isTrue);
    expect(ios.aspectRatioLockEnabled, isFalse);
  });
}
