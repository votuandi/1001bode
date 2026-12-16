import 'package:bode1001/app/licenses.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('giấy phép OFL của Be Vietnam Pro có trong LicenseRegistry', () async {
    registerBundledLicenses();
    final entries = await LicenseRegistry.licenses
        .where((e) => e.packages.contains(beVietnamProLicensePackage))
        .toList();
    expect(entries, hasLength(1));
    final text = entries.single.paragraphs.map((p) => p.text).join('\n');
    expect(text, contains('SIL Open Font License'));
    expect(text, contains('Be Vietnam Pro Project Authors'));
  });
}
