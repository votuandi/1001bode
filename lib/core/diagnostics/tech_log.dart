import 'dart:async';
import 'dart:io';

import 'package:omr/omr.dart';

/// Technical log kept on this device for the last [keep] (US-35): scan
/// error codes, processing times and the kind of uncaught errors. It leaves
/// the device only when the teacher attaches it to a feedback email.
///
/// Rule 7 is kept by construction: the only ways in are [recordScan] and
/// [recordError], which write codes, enum names, durations and type names,
/// never a question, an SBD, a score or an error message.
class TechLog {
  TechLog({required this._directory, this._clock = DateTime.now});

  static const fileName = 'tech_log.txt';
  static const keep = Duration(days: 7);

  final Future<Directory> Function() _directory;
  final DateTime Function() _clock;

  /// Writes run one after another so lines never interleave.
  Future<void> _queue = Future.value();
  bool _pruned = false;

  /// One line per graded picture: outcome, error code or review reasons,
  /// and time spent.
  Future<void> recordScan(ScanResult result) {
    final outcome = switch (result) {
      ScanFailure(:final error) => 'result=failure code=${error.code}',
      ScanSuccess(:final reviewReasons) when reviewReasons.isEmpty =>
        'result=ok',
      ScanSuccess(:final reviewReasons) =>
        'result=review reasons=${reviewReasons.map((r) => r.name).join(',')}',
    };
    return _append('scan', '$outcome ms=${result.elapsedMs}');
  }

  /// One line per uncaught error: where it surfaced and its type only (the
  /// message may quote the teacher's data).
  Future<void> recordError(Object error, {required ErrorSource source}) =>
      _append('error', 'source=${source.name} type=${error.runtimeType}');

  /// The lines of the last [keep], oldest first.
  Future<List<String>> entries() async {
    await _run(() async {
      final file = await _file();
      if (file.existsSync()) await _prune(file);
    });
    final file = await _file();
    if (!file.existsSync()) return const [];
    return (await file.readAsLines()).where((l) => l.isNotEmpty).toList();
  }

  /// Writes `log.txt` (the [header] lines, then [entries]) into [directory]
  /// and returns it.
  Future<File> export({
    required List<String> header,
    required Directory directory,
  }) async {
    final lines = await entries();
    final file = File('${directory.path}/log.txt');
    await file.writeAsString(
      [
        ...header,
        '',
        if (lines.isEmpty) '(no entries)',
        ...lines,
        '',
      ].join('\n'),
      flush: true,
    );
    return file;
  }

  Future<void> _append(String event, String fields) {
    final line = '${_clock().toUtc().toIso8601String()} $event $fields';
    return _run(() async {
      final file = await _file();
      if (!_pruned && file.existsSync()) await _prune(file);
      _pruned = true;
      await file.writeAsString('$line\n', mode: FileMode.append, flush: true);
    });
  }

  /// Drops lines older than [keep] (and any line without a time).
  Future<void> _prune(File file) async {
    final cutoff = _clock().toUtc().subtract(keep);
    final kept = [
      for (final line in await file.readAsLines())
        if (_timeOf(line)?.isAfter(cutoff) ?? false) line,
    ];
    await file.writeAsString(
      kept.isEmpty ? '' : '${kept.join('\n')}\n',
      flush: true,
    );
  }

  static DateTime? _timeOf(String line) {
    final space = line.indexOf(' ');
    return space < 0 ? null : DateTime.tryParse(line.substring(0, space));
  }

  Future<File> _file() async => File('${(await _directory()).path}/$fileName');

  /// Runs [task] after the earlier ones; a failed write is reported to the
  /// caller but does not block the next.
  Future<T> _run<T>(Future<T> Function() task) {
    final result = _queue.then((_) => task());
    _queue = result.then((_) {}, onError: (Object _) {});
    return result;
  }
}

/// Where an uncaught error surfaced.
enum ErrorSource { flutter, platform, scan }
