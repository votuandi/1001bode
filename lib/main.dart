import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'app/licenses.dart';
import 'data/providers.dart';
import 'features/grading/submission_recorder.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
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
  runApp(
    UncontrolledProviderScope(container: container, child: const BodeApp()),
  );
}
