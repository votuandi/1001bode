import 'dart:convert';
import 'dart:typed_data';

/// Text of every page of a PDF built by package `pdf` with
/// `compress: false`, decoded through the `/ToUnicode` map of each embedded
/// font. Each page is the list of strings drawn on it, in drawing order.
List<List<String>> readPdfPages(Uint8List bytes) {
  final text = latin1.decode(bytes);
  final objects = {
    for (final m in RegExp(r'(\d+) 0 obj([\s\S]*?)endobj').allMatches(text))
      int.parse(m.group(1)!): m.group(2)!,
  };

  String streamOf(int id) {
    final body = objects[id]!;
    final m = RegExp(r'stream\r?\n([\s\S]*?)\r?\nendstream').firstMatch(body);
    return m!.group(1)!;
  }

  // Font resource "/F<id>" → code → text.
  final cmaps = <String, Map<int, String>>{};
  for (final MapEntry(key: id, value: body) in objects.entries) {
    final ref = RegExp(r'/ToUnicode (\d+) 0 R').firstMatch(body);
    if (ref == null) continue;
    final map = <int, String>{};
    for (final m in RegExp(
      r'<([0-9A-Fa-f]{4})> <([0-9A-Fa-f]{4})>',
    ).allMatches(streamOf(int.parse(ref.group(1)!)))) {
      map[int.parse(m.group(1)!, radix: 16)] = String.fromCharCode(
        int.parse(m.group(2)!, radix: 16),
      );
    }
    cmaps['/F$id'] = map;
  }

  final pagesRoot = objects.values.firstWhere(
    (b) => b.contains('/Type/Pages') || b.contains('/Type /Pages'),
  );
  final kids = RegExp(r'(\d+) 0 R').allMatches(
    RegExp(r'/Kids\s*\[([^\]]*)\]').firstMatch(pagesRoot)!.group(1)!,
  );

  return [
    for (final kid in kids)
      _pageText(objects[int.parse(kid.group(1)!)]!, streamOf, cmaps),
  ];
}

List<String> _pageText(
  String page,
  String Function(int) streamOf,
  Map<String, Map<int, String>> cmaps,
) {
  final contents = RegExp(r'/Contents\s*(\[[^\]]*\]|\d+ 0 R)')
      .firstMatch(page)!;
  final ids = RegExp(r'(\d+) 0 R').allMatches(contents.group(1)!);
  final out = <String>[];
  for (final id in ids) {
    final content = streamOf(int.parse(id.group(1)!));
    String? font;
    final tokens = RegExp(r'<[0-9a-fA-F]*>|/[^\s\[\]<>/()]+|[^\s\[\]<>/()]+')
        .allMatches(content)
        .map((m) => m.group(0)!);
    String? pendingName;
    String? pendingHex;
    for (final t in tokens) {
      if (t.startsWith('/')) {
        pendingName = t;
      } else if (t == 'Tf') {
        font = pendingName;
      } else if (t.startsWith('<')) {
        pendingHex = t.substring(1, t.length - 1);
      } else if ((t == 'Tj' || t == 'TJ') && pendingHex != null) {
        final map = cmaps[font] ?? const {};
        final buffer = StringBuffer();
        for (var i = 0; i + 4 <= pendingHex.length; i += 4) {
          final code = int.parse(pendingHex.substring(i, i + 4), radix: 16);
          buffer.write(map[code] ?? '\uFFFD');
        }
        out.add(buffer.toString());
        pendingHex = null;
      }
    }
  }
  return out;
}

/// [readPdfPages] of every page joined, with all white space removed, so a
/// sentence can be found however the PDF split it into runs.
String compactPdfText(Uint8List bytes) =>
    readPdfPages(bytes).expand((p) => p).join().replaceAll(RegExp(r'\s'), '');

/// [s] with all white space removed.
String compact(String s) => s.replaceAll(RegExp(r'\s'), '');
