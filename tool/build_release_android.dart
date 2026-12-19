// US-36: Google Play release bundle, signed with the upload key and
// obfuscated.
//
//   SENTRY_DSN=... fvm dart run tool/build_release_android.dart
//
// Needs android/key.properties or BODE_UPLOAD_* variables
// (docs/release/README.md). Refuses to build without them: a debug-signed
// bundle cannot go to the store.
import 'dart:io';

Future<void> main() async {
  final env = Platform.environment;
  if (!File('android/key.properties').existsSync() &&
      (env['BODE_UPLOAD_STORE_FILE'] ?? '').isEmpty) {
    stderr
      ..writeln(
        'Thiếu upload key: tạo android/key.properties '
        '(xem android/key.properties.example)',
      )
      ..writeln(
        'hoặc đặt BODE_UPLOAD_STORE_FILE, BODE_UPLOAD_STORE_PASSWORD, '
        'BODE_UPLOAD_KEY_ALIAS, BODE_UPLOAD_KEY_PASSWORD.',
      );
    exit(1);
  }
  final dsn = env['SENTRY_DSN'] ?? '';
  if (dsn.isEmpty) {
    stderr.writeln('Cảnh báo: SENTRY_DSN rỗng, bản này không gửi báo lỗi.');
  }

  final version = RegExp(
    r'^version:\s*(\S+)',
    multiLine: true,
  ).firstMatch(File('pubspec.yaml').readAsStringSync())!.group(1)!;
  final symbols = 'build/symbols/android/$version';

  final build = await Process.start('fvm', [
    'flutter',
    'build',
    'appbundle',
    '--release',
    '--obfuscate',
    '--split-debug-info=$symbols',
    '--dart-define=SENTRY_DSN=$dsn',
  ], mode: ProcessStartMode.inheritStdio);
  final code = await build.exitCode;
  if (code != 0) exit(code);

  stdout
    ..writeln(
      'Bundle: build/app/outputs/bundle/release/app-release.aab ($version)',
    )
    ..writeln(
      'Lưu thư mục $symbols ngoài repo: cần nó để đọc stack trace '
      'đã obfuscate.',
    );
}
