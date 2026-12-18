import 'package:bode1001/core/images/illustration_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';

void main() {
  test('US-12-AC2 a refusal from the camera or library is reported as '
      'denied, not as an error', () async {
    for (final code in DeviceIllustrationPicker.deniedCodes) {
      final picker = DeviceIllustrationPicker(
        pickImage: (_) async => throw PlatformException(code: code),
      );
      final result = await picker.pick(IllustrationSource.camera);
      expect(result, isA<IllustrationAccessDenied>(), reason: code);
      expect(
        (result as IllustrationAccessDenied).source,
        IllustrationSource.camera,
      );
    }
  });

  test(
    'the chosen source reaches image_picker; no file means cancelled',
    () async {
      final asked = <ImageSource>[];
      final picker = DeviceIllustrationPicker(
        pickImage: (source) async {
          asked.add(source);
          return null;
        },
      );

      expect(
        await picker.pick(IllustrationSource.gallery),
        isA<IllustrationCancelled>(),
      );
      await picker.pick(IllustrationSource.camera);
      expect(asked, [ImageSource.gallery, ImageSource.camera]);
    },
  );

  test('a picked file is read into bytes', () async {
    final picker = DeviceIllustrationPicker(
      pickImage: (_) async =>
          XFile.fromData(Uint8List.fromList([1, 2, 3]), name: 'a.jpg'),
    );

    final result = await picker.pick(IllustrationSource.gallery);

    expect((result as IllustrationPicked).bytes, [1, 2, 3]);
  });

  test('other plugin errors are not hidden', () async {
    final picker = DeviceIllustrationPicker(
      pickImage: (_) async =>
          throw PlatformException(code: 'no_available_camera'),
    );

    expect(
      () => picker.pick(IllustrationSource.camera),
      throwsA(isA<PlatformException>()),
    );
  });

  test('"Mở Cài đặt" opens the app settings', () async {
    var opened = 0;
    final picker = DeviceIllustrationPicker(
      pickImage: (_) async => null,
      openAppSettings: () async {
        opened++;
        return true;
      },
    );

    await picker.openSettings();

    expect(opened, 1);
  });
}
