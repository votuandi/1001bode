import 'dart:io';
import 'dart:typed_data';

import 'package:bode1001/data/submission_images.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory base;

  setUp(() async {
    base = await Directory.systemTemp.createTemp('bode_sheet_images');
  });

  tearDown(() async {
    await base.delete(recursive: true);
  });

  SubmissionImageStore store() => SubmissionImageStore(
    baseDirectory: () async => base,
    compress: (jpeg) async => jpeg,
  );

  test('US-26-AC3 the start-up sweep deletes pictures of an earlier run no '
      'sheet uses, keeps used ones and this run\'s', () async {
    final earlier = store();
    final used = await earlier.save(Uint8List.fromList([1]));
    final orphan = await earlier.save(Uint8List.fromList([2]));
    final hourAgo = DateTime.now().subtract(const Duration(hours: 1));
    for (final path in [used, orphan]) {
      await (await earlier.resolve(path)).setLastModified(hourAgo);
    }
    final later = store();
    final fresh = await later.save(Uint8List.fromList([3]));

    final removed = await later.deleteOrphans(
      (paths) async => paths.intersection({used}),
    );

    expect(removed, 1);
    expect(await (await later.resolve(orphan)).exists(), isFalse);
    expect(await (await later.resolve(used)).exists(), isTrue);
    expect(await (await later.resolve(fresh)).exists(), isTrue);
  });

  test('no folder yet: nothing to sweep', () async {
    expect(await store().deleteOrphans((p) async => p), 0);
  });
}
