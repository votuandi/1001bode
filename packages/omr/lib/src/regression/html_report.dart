/// Báo cáo HTML một tệp của bộ ảnh hồi quy: mỗi ảnh chưa đúng hoàn toàn có
/// ảnh đã nắn với ô sai khoanh đỏ. Báo cáo chứa ảnh phiếu: chỉ để trên máy
/// dev, không đính kèm ra ngoài.
library;

import 'dart:convert';

import '../sheet_layout/sheet_layout.dart';
import 'evaluate.dart';
import 'fixture.dart';
import 'report.dart';

String renderHtmlReport(
  RegressionReport report,
  Map<String, List<int>> overlays,
) {
  final s = report.summary;
  final e = const HtmlEscape();
  String rate(double? r) => r == null ? '—' : formatPercent(r);
  final b = StringBuffer()
    ..writeln('<!DOCTYPE html>')
    ..writeln('<html lang="vi"><head><meta charset="utf-8">')
    ..writeln('<title>Bộ ảnh hồi quy OMR</title>')
    ..writeln(
      '<style>body{font-family:sans-serif;margin:24px;max-width:1100px}'
      'table{border-collapse:collapse}td,th{border:1px solid #ccc;'
      'padding:4px 8px;text-align:left}.bad{color:#b00020}'
      'img{max-width:100%;border:1px solid #999}'
      '.filters label{margin-right:16px}</style>',
    )
    ..writeln('</head><body>')
    ..writeln('<h1>Bộ ảnh hồi quy OMR</h1>')
    ..writeln('<table>')
    ..writeln(
      '<tr><th>Số ảnh</th><td>${s.photos} (thật ${s.realPhotos}, '
      'tổng hợp ${s.syntheticPhotos}, không chấm được '
      '${s.unreadablePhotos})</td></tr>',
    )
    ..writeln(
      '<tr><th>Ô đọc đúng</th><td>${rate(s.bubbleRate)} '
      '(${s.correctBubbles}/${s.bubbles}; sát ngưỡng ${s.uncertainBubbles}, '
      'sai ${s.wrongBubbles})</td></tr>',
    )
    ..writeln(
      '<tr><th>Phiếu đúng hoàn toàn</th><td>${rate(s.fullyCorrectRate)} '
      '(${s.fullyCorrectPhotos}/${s.photos})</td></tr>',
    )
    ..writeln(
      '<tr><th>Phiếu cần xem lại</th><td>${rate(s.reviewPhotoRate)} '
      '(${s.reviewPhotos}/${s.photos})</td></tr>',
    )
    ..writeln('<tr><th>Câu cần xem lại</th><td>${s.reviewQuestions}</td></tr>')
    ..writeln(
      '<tr><th>Lỗi im lặng</th><td class="${s.silentErrors > 0 ? 'bad' : ''}">'
      '${s.silentErrors}</td></tr>',
    );
  for (final g in report.gates) {
    b.writeln(
      '<tr><th>${e.convert(g.spec.id)}</th><td>${g.status.name} — '
      '${e.convert(g.reason)}</td></tr>',
    );
  }
  b.writeln('</table>');

  if (s.realPhotos > 0 && s.syntheticPhotos > 0) {
    b.writeln(
      '<h2>Theo nguồn ảnh</h2><table><tr><th></th><th>Ô đọc đúng</th>'
      '<th>Phiếu đúng hoàn toàn</th><th>Phiếu cần xem lại</th>'
      '<th>Lỗi im lặng</th></tr>',
    );
    for (final (label, x) in [
      ('Ảnh thật', report.realSummary),
      ('Ảnh tổng hợp', report.syntheticSummary),
    ]) {
      b.writeln(
        '<tr><th>$label (${x.photos})</th><td>${rate(x.bubbleRate)}</td>'
        '<td>${rate(x.fullyCorrectRate)}</td>'
        '<td>${rate(x.reviewPhotoRate)}</td>'
        '<td class="${x.silentErrors > 0 ? 'bad' : ''}">${x.silentErrors}'
        '</td></tr>',
      );
    }
    b.writeln('</table>');
  }

  for (final sheet in report.sheets) {
    if (sheet.parts.isEmpty || sheet.summary.photos == 0) continue;
    final source = sheet.source == FixtureSource.real
        ? 'ảnh chụp thật'
        : 'ảnh tổng hợp';
    b.writeln(
      '<h2>Phiếu 3 phần, $source (${sheet.summary.photos})</h2>'
      '<table><tr><th></th><th>Ô đọc đúng</th><th>Câu hoặc ý đúng</th>'
      '<th>Cần xem lại</th><th>Lỗi im lặng</th></tr>',
    );
    for (final part in SheetPart.values) {
      final x = sheet.parts[part]!;
      b.writeln(
        '<tr><th>Phần ${part.numeral}</th>'
        '<td>${rate(x.bubbleRate)} (${x.correctBubbles}/${x.bubbles})</td>'
        '<td>${x.correctItems}/${x.items}</td><td>${x.reviewItems}</td>'
        '<td class="${x.silentErrors > 0 ? 'bad' : ''}">${x.silentErrors}'
        '</td></tr>',
      );
    }
    b.writeln('</table>');
  }

  final c = report.comparison;
  if (c != null) {
    b
      ..writeln('<h2>So với lần trước</h2><table>')
      ..writeln(
        '<tr><th>Ô đọc đúng</th><td>${rate(c.previous.bubbleRate)} → '
        '${rate(s.bubbleRate)}</td></tr>',
      )
      ..writeln(
        '<tr><th>Lỗi im lặng</th><td>${c.previous.silentErrors} → '
        '${s.silentErrors}</td></tr>',
      );
    for (final entry in c.changedPhotos.entries) {
      b.writeln(
        '<tr><th>${e.convert(entry.key)}</th><td>${entry.value.$1} → '
        '${entry.value.$2} ô đúng</td></tr>',
      );
    }
    b.writeln('</table>');
  }

  final silent = [
    for (final p in report.photos)
      if (p.silentErrors > 0) p,
  ];
  b.writeln('<h2>Lỗi im lặng (${silent.length} ảnh)</h2>');
  if (silent.isEmpty) {
    b.writeln('<p>Không có.</p>');
  } else {
    b.writeln('<ul>');
    for (final p in silent) {
      b.writeln(
        '<li class="bad"><a href="#${_anchor(p.fixture.name)}">'
        '${e.convert(p.fixture.name)}</a>: ${p.silentErrors} lỗi im lặng</li>',
      );
    }
    b.writeln('</ul>');
  }

  // Bộ lọc: sửa lỗi im lặng trước (US-31).
  b
    ..writeln('<h2>Ảnh chưa đúng hoàn toàn</h2>')
    ..writeln(
      '<p class="filters">'
      '<label><input type="radio" name="f" value="all" checked> Tất cả</label>'
      '<label><input type="radio" name="f" value="silent"> Chỉ lỗi im lặng'
      '</label>'
      '<label><input type="radio" name="f" value="real"> Chỉ ảnh thật</label>'
      '<label><input type="radio" name="f" value="synthetic"> Chỉ ảnh tổng hợp'
      '</label></p>',
    )
    ..writeln(
      '<script>document.addEventListener("change",function(ev){'
      'if(ev.target.name!=="f")return;var v=ev.target.value;'
      'document.querySelectorAll("section.photo").forEach(function(s){'
      'var show=v==="all"||(v==="silent"&&s.dataset.silent==="1")||'
      's.dataset.source===v;s.style.display=show?"":"none";});});</script>',
    );
  for (final p in report.photos) {
    if (p.fullyCorrect) continue;
    final f = p.fixture;
    b
      ..writeln(
        '<section class="photo" id="${_anchor(f.name)}" '
        'data-source="${f.source.name}" '
        'data-silent="${p.silentErrors > 0 ? 1 : 0}">',
      )
      ..writeln('<h3>${e.convert(f.name)}</h3>')
      ..writeln(
        '<p>${e.convert(f.source.name)} · '
        '${e.convert(f.conditions.entries.map((c) => '${c.key}=${c.value}').join(', '))}'
        '${f.sheet.id == null ? '' : ' · phiếu ${e.convert(f.sheet.id!)}'}</p>',
      );
    if (p.scanError != null) {
      b.writeln('<p class="bad">Không chấm được: ${p.scanError!.code}</p>');
      b.writeln('</section>');
      continue;
    }
    b.writeln('<p>SBD: ${p.studentId.name} · mã đề: ${p.variantCode.name}</p>');
    b.writeln(
      '<table><tr><th>Câu</th><th>Mong đợi</th><th>Đọc</th><th>Kết luận</th>'
      '<th>Ghi chú</th></tr>',
    );
    for (final q in p.questions) {
      if (q.outcome == QuestionOutcome.correct) continue;
      final cls = q.outcome == QuestionOutcome.silentError ? 'bad' : '';
      b.writeln(
        '<tr class="$cls"><td>${q.label}</td>'
        '<td>${e.convert(q.expected.isEmpty ? '(trống)' : q.expected)}</td>'
        '<td>${e.convert(q.read.isEmpty ? '(trống)' : q.read)}</td>'
        '<td>${q.outcome.name}</td>'
        '<td>${e.convert(f.sheet.notes[q.label] ?? '')}</td></tr>',
      );
    }
    b.writeln('</table>');
    final img = overlays[f.name];
    if (img != null) {
      b.writeln(
        '<p>Đỏ: ô đọc sai. Cam: ô sát ngưỡng.</p>'
        '<img alt="${e.convert(f.name)}" '
        'src="data:image/jpeg;base64,${base64Encode(img)}">',
      );
    }
    b.writeln('</section>');
  }
  b.writeln('</body></html>');
  return b.toString();
}

String _anchor(String name) =>
    'p-${name.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_')}';
