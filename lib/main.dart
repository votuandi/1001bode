import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

import 'app/app.dart';
import 'app/licenses.dart';
import 'core/diagnostics/crash_reporting.dart';
import 'core/diagnostics/release_logging.dart';
import 'data/providers.dart';
import 'features/grading/submission_recorder.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  silenceDebugLogs();
  registerBundledLicenses();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final container = ProviderContainer();
  // Illustrations left by an earlier run (closed during an undo window);
  // a failure only means they wait for the next start.
  unawaited(
    container
        .read(questionImageStoreProvider)
        .deleteOrphans()
        .then((_) {}, onError: (Object _) {}),
  );
  // Pictures of graded sheets deleted while the app closed during undo.
  unawaited(
    container
        .read(submissionImageStoreProvider)
        .deleteOrphans(
          container.read(submissionRepositoryProvider).usedImagePaths,
        )
        .then((_) {}, onError: (Object _) {}),
  );
  // Backup zips shared more than an hour ago (US-32, rule 7).
  unawaited(
    container
        .read(backupServiceProvider)
        .deleteStaleBackups()
        .then((_) {}, onError: (Object _) {}),
  );
  // The intro screens open by themselves once (US-33-AC1).
  await container.read(showOnboardingAtStartProvider.notifier).load();
  // US-35: uncaught errors go to the local technical log, then to crash
  // reporting when the build has a DSN and the teacher left it on.
  logUncaughtErrors(container.read(techLogProvider));
  void run() => runApp(
    UncontrolledProviderScope(container: container, child: const BodeApp()),
  );
  if (container.read(crashReporterProvider).available &&
      await _crashReportsEnabled(container)) {
    await SentryFlutter.init(
      (options) => configureCrashReporting(options, dsn: sentryDsn),
      appRunner: run,
    );
  } else {
    run();
  }
}

/// The stored setting; on when it cannot be read (the default).
Future<bool> _crashReportsEnabled(ProviderContainer container) async {
  try {
    return await container
        .read(settingsRepositoryProvider)
        .getCrashReportsEnabled();
  } on Object {
    return true;
  }
}
