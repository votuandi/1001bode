import 'package:file_selector/file_selector.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart' as share;

/// Lets the teacher choose a backup file; returns its path, or null when
/// nothing was chosen. Tests override it.
typedef BackupFilePickerFn = Future<String?> Function();

final backupFilePickerProvider = Provider<BackupFilePickerFn>(
  (ref) => () async {
    final file = await openFile(
      acceptedTypeGroups: const [
        XTypeGroup(
          label: 'zip',
          extensions: ['zip'],
          mimeTypes: [
            'application/zip',
            'application/x-zip-compressed',
            'application/octet-stream',
          ],
          uniformTypeIdentifiers: ['public.zip-archive', 'public.data'],
        ),
      ],
    );
    return file?.path;
  },
);

/// Opens the system share sheet for a backup at [path]. The file goes only
/// where the teacher sends it (AGENTS.md rule 7). Returns true only when the
/// sheet reports that a target was chosen; closing it, or a platform that
/// cannot tell, gives false. Tests override it.
typedef BackupSharerFn = Future<bool> Function(
  String path,
  String fileName,
  Rect? origin,
);

final backupSharerProvider = Provider<BackupSharerFn>(
  (ref) => (path, fileName, origin) async {
    final result = await share.SharePlus.instance.share(
      share.ShareParams(
        files: [share.XFile(path, mimeType: 'application/zip', name: fileName)],
        fileNameOverrides: [fileName],
        sharePositionOrigin: origin,
      ),
    );
    return result.status == share.ShareResultStatus.success;
  },
);
