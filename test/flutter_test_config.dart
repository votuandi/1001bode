import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

/// Widget tests fail after 30 s instead of Flutter's default 10 minutes, so a
/// hung test (a Drift future awaited on the fake clock, a pending timer)
/// reports its stack quickly. A test that is slow on purpose passes its own
/// `timeout:`. Plain `test()` already defaults to 30 s.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  AutomatedTestWidgetsFlutterBinding.ensureInitialized().defaultTestTimeout =
      const Timeout(Duration(seconds: 30));
  await testMain();
}
