import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:bode1001/domain/roster.dart';
import 'package:bode1001/data/repositories/roster_repository.dart';

import 'dart:io';

import 'package:bode1001/app/app.dart';
import 'package:bode1001/features/settings/classes_screen.dart';
import 'package:bode1001/core/diagnostics/crash_reporting.dart';
import 'package:bode1001/core/diagnostics/tech_log.dart';
import 'package:bode1001/core/links/external_links.dart';
import 'package:bode1001/data/database.dart';
import 'package:bode1001/data/providers.dart';
import 'package:bode1001/data/repositories/exam_set_repository.dart';
import 'package:bode1001/data/repositories/settings_repository.dart';
import 'package:bode1001/domain/grading_feedback_settings.dart';
import 'package:bode1001/domain/new_exam_set_defaults.dart';
import 'package:bode1001/domain/scoring.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/layout_checks.dart';
import '../../support/test_database.dart';

class _FakeLinks implements ExternalLinks {
  final pages = <Uri>[];
  final external = <Uri>[];
  var opens = true;

  @override
  Future<bool> openPage(Uri uri) async {
    pages.add(uri);
    return opens;
  }

  @override
  Future<bool> openExternal(Uri uri) async {
    external.add(uri);
    return opens;
  }
}

const _info = (version: '1.2.3', packageName: 'vn.bode1001.test', ios: false);

Future<void> _pumpApp(
  WidgetTester tester,
  AppDatabase db, {
  _FakeLinks? links,
  List<Override> extra = const [],
}) async {
  await tester.pumpWidget(
    ProviderScope(
      // A new scope each time: like opening the app again on the same file.
      key: UniqueKey(),
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        appInfoProvider.overrideWith((ref) async => _info),
        externalLinksProvider.overrideWithValue(links ?? _FakeLinks()),
        ...extra,
      ],
      child: const BodeApp(),
    ),
  );
  await settle(tester);
}

Future<void> _openSettings(WidgetTester tester) async {
  await tester.tap(find.text('Cài đặt'));
  await settle(tester);
}

Future<void> _reveal(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      100,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await tester.ensureVisible(finder);
  await tester.pump();
}

Future<void> _tapTile(WidgetTester tester, String key) async {
  await _reveal(tester, find.byKey(Key(key)));
  await tester.tap(find.byKey(Key(key)));
  await settle(tester);
}

String _value(WidgetTester tester, String key) =>
    tester.widget<Text>(find.byKey(Key('$key-value'))).data!;

Future<void> _typeNumber(WidgetTester tester, String field, String text) async {
  await tester.enterText(find.byKey(Key(field)), text);
  await tester.pump();
  await tester.tap(find.byKey(Key('$field-save')));
  await settle(tester);
}

void main() {
  testWidgets(
    'US-41-R1 damaged file after a valid row preserves preview and saved class',
    (tester) async {
      final db = openTestDatabase();
      addTearDown(db.close);
      await runDb(
        tester,
        () => RosterRepository(db).save(null, '10A1', [('012345', 'An')]),
      );
      final zip = Archive()
        ..addFile(
          ArchiveFile.bytes(
            'xl/worksheets/sheet1.xml',
            utf8.encode('''<worksheet><sheetData>
 <row><c t="inlineStr"><is><t>SBD</t></is></c><c t="inlineStr"><is><t>Họ tên</t></is></c></row>
 <row><c><v>12346</v></c><c t="inlineStr"><is><t>Bình</t></is></c></row>
 <row><c><v>12347</v></c><c t="s"><v>99</v></c></row>
 </sheetData></worksheet>'''),
          ),
        );
      await _pumpApp(
        tester,
        db,
        extra: [
          rosterPickerProvider.overrideWithValue(
            () async => parseRoster(ZipEncoder().encode(zip)),
          ),
        ],
      );
      await _openSettings(tester);
      await _tapTile(tester, 'settingsClasses');
      await tester.tap(find.text('10A1'));
      await settle(tester);
      await tester.tap(find.text('Nhập từ Excel'));
      await settle(tester);
      expect(find.textContaining('Không đọc được danh sách'), findsOneWidget);
      expect(find.text('An'), findsOneWidget);
      expect(find.text('Bình'), findsNothing);
      await tester.tap(find.text('Lưu'));
      await settle(tester);
      expect(find.byKey(const Key('className')), findsNothing);
      await tester.tap(find.text('10A1'));
      await settle(tester);
      expect(find.text('An'), findsOneWidget);
      expect(find.text('1 học sinh'), findsOneWidget);
      expect(find.text('Bình'), findsNothing);
    },
  );

  testWidgets('US-41-AC1 preview duplicates, edit and save', (tester) async {
    final db = openTestDatabase();
    addTearDown(db.close);
    await _pumpApp(
      tester,
      db,
      extra: [
        rosterPickerProvider.overrideWithValue(
          () async => [('012345', 'An'), ('012345', 'Bình')],
        ),
      ],
    );
    await _openSettings(tester);
    await _tapTile(tester, 'settingsClasses');
    await tester.tap(find.text('Lớp mới'));
    await settle(tester);
    await tester.enterText(find.byKey(const Key('className')), '10A2');
    await tester.tap(find.text('Nhập từ Excel'));
    await settle(tester);
    expect(find.text('Trùng SBD'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Lưu'))
          .onPressed,
      isNull,
    );
    await tester.tap(find.text('Bình'));
    await settle(tester);
    await tester.enterText(find.byKey(const Key('pupilCode')), '012346');
    await tester.pump();
    await tester.tap(find.text('Xong'));
    await settle(tester);
    expect(find.byType(AlertDialog), findsNothing);
    await tester.tap(find.text('Lưu'));
    await settle(tester);
    expect(find.byKey(const Key('className')), findsNothing);
    expect(find.text('10A2'), findsOneWidget);
    expect(find.text('2 học sinh'), findsOneWidget);
  });

  testWidgets('US-41 create a class manually and reopen it', (tester) async {
    final db = openTestDatabase();
    addTearDown(db.close);
    await _pumpApp(tester, db);
    await _openSettings(tester);
    await _tapTile(tester, 'settingsClasses');
    await tester.tap(find.text('Lớp mới'));
    await settle(tester);
    await tester.enterText(find.byKey(const Key('className')), '10A1');
    await tester.tap(find.text('Thêm học sinh'));
    await settle(tester);
    await tester.enterText(find.byKey(const Key('pupilCode')), '012345');
    await tester.enterText(find.byKey(const Key('pupilName')), 'An');
    await tester.pump();
    await tester.tap(find.text('Xong'));
    await settle(tester);
    expect(find.byType(AlertDialog), findsNothing);
    await tester.tap(find.text('Lưu'));
    await settle(tester);
    expect(find.byKey(const Key('className')), findsNothing);
    await tester.tap(find.text('10A1'));
    await settle(tester);
    expect(find.text('An'), findsOneWidget);
  });

  setUpAll(loadAppFonts);

  for (final (size, scale) in [
    (const Size(390, 844), 1.0),
    (const Size(320, 640), 2.0),
  ]) {
    testWidgets('US-34 T01 shows the six groups and the build version '
        '(${size.width.toInt()} dp, $scale×)', (tester) async {
      setPhone(tester, logicalSize: size, textScale: scale);
      final db = openTestDatabase();
      addTearDown(db.close);
      await _pumpApp(tester, db);
      await _openSettings(tester);

      // In screen order, so the list only scrolls down.
      for (final finder in [
        find.text('IN ẤN VÀ PHÂN LOẠI'),
        find.text('MẶC ĐỊNH CHO BỘ ĐỀ MỚI'),
        for (final key in [
          'settingsDefaultMaxScore',
          'settingsDefaultRounding',
          'settingsDefaultVariantCount',
          'settingsDefaultFontSize',
        ])
          find.byKey(Key(key)),
        find.text('CHẤM BÀI'),
        find.byKey(const Key('settingsGradingAutoAdvance')),
        find.text('DỮ LIỆU'),
        find.text('HỖ TRỢ'),
        find.byKey(const Key('settingsSendFeedback')),
        find.byKey(const Key('settingsRateApp')),
        find.byKey(const Key('settingsCrashReports')),
        find.text('VỀ APP'),
        find.byKey(const Key('settingsPrivacyPolicy')),
        find.byKey(const Key('settingsTerms')),
      ]) {
        await _reveal(tester, finder);
        expect(finder, findsOneWidget);
        expectNoClippedText(tester);
      }
      await _reveal(tester, find.byKey(const Key('settingsVersion')));
      // US-34-AC3: the version comes from the build, not from a string.
      expect(find.text('1001 bộ đề · phiên bản 1.2.3'), findsOneWidget);
      expectNoClippedText(tester);
    });
  }

  testWidgets('US-34-AC1 every change is saved at once and still there '
      'after the app opens again', (tester) async {
    setPhone(tester);
    final db = openTestDatabase();
    addTearDown(db.close);
    final settings = SettingsRepository(db);
    await _pumpApp(tester, db);
    await _openSettings(tester);

    expect(_value(tester, 'settingsDefaultMaxScore'), '10');
    await _tapTile(tester, 'settingsDefaultMaxScore');
    expect(find.text('Chỉ áp dụng cho bộ đề tạo sau khi đổi.'), findsOneWidget);
    await _typeNumber(tester, 'settingsDefaultMaxScoreField', '0');
    expect(
      find.text('Điểm tối đa phải lớn hơn 0 và không quá 100'),
      findsOneWidget,
    );
    await _typeNumber(tester, 'settingsDefaultMaxScoreField', '100');
    expect(_value(tester, 'settingsDefaultMaxScore'), '100');

    await _tapTile(tester, 'settingsDefaultRounding');
    await tester.tap(find.byKey(const Key('settingsDefaultRoundingOption-1')));
    await settle(tester);
    expect(_value(tester, 'settingsDefaultRounding'), '0,1');

    await _tapTile(tester, 'settingsDefaultVariantCount');
    await _typeNumber(tester, 'settingsDefaultVariantCountField', '25');
    expect(find.text('Số mã đề từ 1 đến 24'), findsOneWidget);
    await _typeNumber(tester, 'settingsDefaultVariantCountField', '6');
    expect(_value(tester, 'settingsDefaultVariantCount'), '6');

    await _tapTile(tester, 'settingsDefaultFontSize');
    await tester.tap(find.byKey(const Key('settingsDefaultFontSizeOption-2')));
    await settle(tester);
    expect(_value(tester, 'settingsDefaultFontSize'), '13 pt');

    await _tapTile(tester, 'settingsGradingAutoAdvance');

    const saved = NewExamSetDefaults(
      maxScore: 100,
      rounding: ScoreRounding.tenth,
      variantCount: 6,
      pdfFontSize: 13,
    );
    expect(await runDb(tester, settings.getNewExamSetDefaults), saved);
    expect(
      await runDb(tester, settings.getGradingFeedback),
      const GradingFeedbackSettings(autoAdvance: false),
    );

    // Open the app again on the same database.
    await _pumpApp(tester, db);
    await _openSettings(tester);
    expect(_value(tester, 'settingsDefaultMaxScore'), '100');
    expect(_value(tester, 'settingsDefaultRounding'), '0,1');
    expect(_value(tester, 'settingsDefaultVariantCount'), '6');
    expect(_value(tester, 'settingsDefaultFontSize'), '13 pt');
    await _reveal(tester, find.byKey(const Key('settingsGradingAutoAdvance')));
    expect(
      tester
          .widget<SwitchListTile>(
            find.byKey(const Key('settingsGradingAutoAdvance')),
          )
          .value,
      isFalse,
    );
  });

  testWidgets('US-34-AC2 a new set starts with the defaults; changing them '
      'later leaves it as it is', (tester) async {
    setPhone(tester);
    final db = openTestDatabase();
    addTearDown(db.close);
    final settings = SettingsRepository(db);
    await runDb(
      tester,
      () => settings.saveNewExamSetDefaults(
        const NewExamSetDefaults(
          maxScore: 100,
          rounding: ScoreRounding.tenth,
          variantCount: 6,
          pdfFontSize: 13,
        ),
      ),
    );
    await _pumpApp(tester, db);
    await tester.tap(find.text('Tạo bộ đề đầu tiên'));
    await settle(tester);

    TextField field(String key) => tester.widget<TextField>(
      find.descendant(
        of: find.byKey(Key(key)),
        matching: find.byType(TextField),
      ),
    );
    expect(field('examSetMaxScoreField').controller!.text, '100');
    expect(
      tester
          .widget<SegmentedButton<ScoreRounding>>(
            find.byKey(const Key('examSetRounding')),
          )
          .selected,
      {ScoreRounding.tenth},
    );

    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('examSetTitleField')),
        matching: find.byType(TextField),
      ),
      'Kiểm tra 15 phút',
    );
    await tester.tap(find.byKey(const Key('examSetSubjectField')));
    await settle(tester);
    await tester.tap(find.text('Toán').last);
    await settle(tester);
    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('examSetQuestionCountField')),
        matching: find.byType(TextField),
      ),
      '20',
    );
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('examSetSave')));
    await tester.tap(find.byKey(const Key('examSetSave')));
    await settle(tester);

    final sets = ExamSetRepository(db);
    final [created] = await runDb(tester, () => sets.watchExamSets().first);
    expect(created.maxScore, 100);
    expect(created.roundingStep, 0.1);
    expect(created.firstVariantCount, 6);
    expect(created.paperFontSize, 13);

    await runDb(
      tester,
      () => settings.saveNewExamSetDefaults(const NewExamSetDefaults()),
    );
    final after = (await runDb(tester, () => sets.getExamSet(created.id)))!;
    expect(after.maxScore, 100);
    expect(after.roundingStep, 0.1);
    expect(after.firstVariantCount, 6);
    expect(after.paperFontSize, 13);
    // Unmount before the database closes.
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('US-34 feedback, rating and the policy pages open; a failure '
      'is said, not hidden', (tester) async {
    setPhone(tester);
    final db = openTestDatabase();
    addTearDown(db.close);
    final links = _FakeLinks();
    await _pumpApp(tester, db, links: links);
    await _openSettings(tester);

    await _tapTile(tester, 'settingsPrivacyPolicy');
    await _tapTile(tester, 'settingsTerms');
    expect(links.pages, [AppLinks.privacyPolicy, AppLinks.terms]);

    await _tapTile(tester, 'settingsSendFeedback');
    // US-35: without the technical log it is the plain email of US-34.
    await tester.tap(find.text('Không'));
    await settle(tester);
    final mail = links.external.single;
    expect(mail.scheme, 'mailto');
    expect(mail.path, AppLinks.feedbackEmail);
    expect(mail.queryParameters['subject'], 'Góp ý 1001 bộ đề v1.2.3');

    await _tapTile(tester, 'settingsRateApp');
    expect(
      links.external.last.toString(),
      'https://play.google.com/store/apps/details?id=vn.bode1001.test',
    );
    expect(find.byType(SnackBar), findsNothing);

    links.opens = false;
    await _tapTile(tester, 'settingsPrivacyPolicy');
    expect(
      find.text(
        'Không mở được. Kiểm tra trình duyệt hoặc ứng dụng email trên máy.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('US-35 "Gửi báo lỗi tự động" is on by default; turning it off '
      'is saved and stops reporting', (tester) async {
    setPhone(tester);
    final db = openTestDatabase();
    addTearDown(db.close);
    final changes = <bool>[];
    var running = true;
    final reporter = CrashReporter(
      dsn: 'https://key@example.invalid/1',
      start: (_) async {
        changes.add(true);
        running = true;
      },
      stop: () async {
        changes.add(false);
        running = false;
      },
      isRunning: () => running,
    );
    await _pumpApp(
      tester,
      db,
      extra: [crashReporterProvider.overrideWithValue(reporter)],
    );
    await _openSettings(tester);
    final tile = find.byKey(const Key('settingsCrashReports'));
    await _reveal(tester, tile);
    expect(find.text('Gửi báo lỗi tự động'), findsOneWidget);
    expect(tester.widget<SwitchListTile>(tile).value, isTrue);

    await tester.runAsync(() async {
      await tester.tap(tile);
      await tester.pump();
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await settle(tester);
    expect(tester.widget<SwitchListTile>(tile).value, isFalse);
    expect(await SettingsRepository(db).getCrashReportsEnabled(), isFalse);
    expect(changes, [false]);
  });

  testWidgets('US-35 "Gửi góp ý" asks before attaching the technical log; '
      '"Có" shares log.txt for the email', (tester) async {
    setPhone(tester);
    final db = openTestDatabase();
    addTearDown(db.close);
    final dir = Directory.systemTemp.createTempSync('bode_feedback');
    addTearDown(() => dir.deleteSync(recursive: true));
    final log = TechLog(directory: () async => dir);
    final shared = <(String, String, String, String)>[];
    final links = _FakeLinks();
    await _pumpApp(
      tester,
      db,
      links: links,
      extra: [
        techLogProvider.overrideWithValue(log),
        deviceDescriptionProvider.overrideWith((ref) async => 'Pixel 8'),
        feedbackLogDirectoryProvider.overrideWithValue(() async => dir),
        feedbackLogSharerProvider.overrideWithValue((
          path,
          subject,
          text,
        ) async {
          shared.add((path, subject, text, File(path).readAsStringSync()));
          return true;
        }),
      ],
    );
    await tester.runAsync(
      () => log.recordError(StateError('x'), source: ErrorSource.flutter),
    );
    await _openSettings(tester);

    await _tapTile(tester, 'settingsSendFeedback');
    expect(
      find.text('Đính kèm nhật ký kỹ thuật (không chứa dữ liệu học sinh)?'),
      findsOneWidget,
    );
    // Closing the dialog sends nothing.
    await tester.tapAt(const Offset(5, 5));
    await settle(tester);
    expect(shared, isEmpty);
    expect(links.external, isEmpty);

    await _tapTile(tester, 'settingsSendFeedback');
    await tester.runAsync(() async {
      await tester.tap(find.text('Có'));
      // Real file reads and writes: wait for them outside fake time.
      for (var i = 0; i < 100 && shared.isEmpty; i++) {
        await tester.pump();
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    });
    await settle(tester);
    final [(path, subject, text, content)] = shared;
    expect(path, endsWith('log.txt'));
    expect(subject, 'Góp ý 1001 bộ đề v1.2.3');
    expect(text, contains('gopy@1001bode.vn'));
    expect(content, contains('device: Pixel 8'));
    expect(content, contains('error source=flutter type=StateError'));
    expect(links.external, isEmpty);
    expect(find.byType(SnackBar), findsNothing);
  });
}
