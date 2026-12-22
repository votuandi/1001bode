import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:xml/xml.dart';

import 'paste_parser.dart';
import 'question_draft.dart';

enum DocxFailure { wrongType, damaged, tooLarge }

/// Carries no file contents, names or XML into error reporting.
class DocxException implements Exception {
  const DocxException(this.failure);
  final DocxFailure failure;
}

class DocxDocument {
  const DocxDocument({required this.questions, required this.images});

  final List<PastedQuestion> questions;

  /// Temporary image identifiers used by drafts, not filesystem paths.
  final Map<String, List<Uint8List>> images;
}

const maxDocxBytes = 32 * 1024 * 1024;
const _maxUnpackedBytes = 128 * 1024 * 1024;
const _equation = '\uE002';
const _badImage = '\uE003';
final _imageToken = RegExp('\uE000(\\d+)\uE001');

/// Reads OOXML locally. Run in an isolate; no external relationships are fetched.
/// The text grammar and ambiguity handling remain those of US-15.
DocxDocument parseDocx(List<int> bytes, {String fileName = 'document.docx'}) {
  if (!fileName.toLowerCase().endsWith('.docx')) {
    throw const DocxException(DocxFailure.wrongType);
  }
  if (bytes.length > maxDocxBytes) {
    throw const DocxException(DocxFailure.tooLarge);
  }
  try {
    final archive = ZipDecoder().decodeBytes(bytes, verify: true);
    if (archive.length > 5000 ||
        archive.fold<int>(0, (n, f) => n + f.size) > _maxUnpackedBytes) {
      throw const DocxException(DocxFailure.tooLarge);
    }
    final entries = {for (final f in archive) f.name: f};
    XmlDocument? xml(String name) {
      final part = entries[name];
      if (part == null) return null;
      if (part.size > 16 * 1024 * 1024) {
        throw const DocxException(DocxFailure.tooLarge);
      }
      return XmlDocument.parse(utf8.decode(part.content));
    }

    final document = xml('word/document.xml');
    final types = xml('[Content_Types].xml');
    if (document == null ||
        types == null ||
        !_elements(types, 'Override').any(
          (e) => _attr(e, 'ContentType') == 'application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml',
        )) {
      throw const DocxException(DocxFailure.wrongType);
    }
    final body = _elements(document, 'body').firstOrNull;
    if (body == null) throw const DocxException(DocxFailure.damaged);
    final relationships = <String, String>{};
    final rels = xml('word/_rels/document.xml.rels');
    if (rels != null) {
      for (final rel in _elements(rels, 'Relationship')) {
        if (_attr(rel, 'TargetMode') == 'External') continue;
        final target = _attr(rel, 'Target');
        final id = _attr(rel, 'Id');
        if (id == null || target == null) continue;
        final path = Uri.parse('word/document.xml').resolve(target).path;
        if (path.startsWith('word/media/')) relationships[id] = path;
      }
    }
    final stylesDoc = xml('word/styles.xml');
    final styles = <String, XmlElement>{
      if (stylesDoc != null)
        for (final s in _elements(stylesDoc, 'style'))
          if (_attr(s, 'styleId') case final String id) id: s,
    };
    final imageNames = <String>[];
    final rawImages = <String, Uint8List>{};
    final images = <String, List<Uint8List>>{};

    String picture(XmlElement node) {
      final id = _attr(node, 'embed') ?? _attr(node, 'id');
      final path = relationships[id];
      final part = entries[path];
      if (part == null) return _badImage;
      rawImages[path!] = part.content;
      imageNames.add(path);
      return '\uE000${imageNames.length - 1}\uE001';
    }

    _RunStyle styleOf(
      XmlElement? properties, [
      _RunStyle inherited = const _RunStyle(),
    ]) {
      var result = inherited;
      if (properties == null) return result;
      for (final item in properties.childElements) {
        final value = _attr(item, 'val');
        final enabled = !['0', 'false', 'off', 'none'].contains(value);
        switch (item.name.local) {
          case 'b':
            result = result.copy(bold: enabled);
          case 'u':
            result = result.copy(underline: enabled);
          case 'color':
            final rgb = int.tryParse(value ?? '', radix: 16);
            result = result.copy(
              red:
                  rgb != null &&
                  (rgb >> 16 & 255) >= 180 &&
                  (rgb >> 8 & 255) < 100 &&
                  (rgb & 255) < 100,
            );
        }
      }
      return result;
    }

    _RunStyle namedStyle(String? id, [Set<String>? seen]) {
      final visited = seen ?? <String>{};
      if (id == null || !visited.add(id)) return const _RunStyle();
      final s = styles[id];
      if (s == null) return const _RunStyle();
      return styleOf(
        _child(s, 'rPr'),
        namedStyle(_attr(_child(s, 'basedOn'), 'val'), visited),
      );
    }

    String paragraph(XmlElement p) {
      final buffer = StringBuffer();
      final marked = <bool>[];
      final pPr = _child(p, 'pPr');
      final base = namedStyle(_attr(_child(pPr, 'pStyle'), 'val'));
      void add(String text, [bool correct = false]) {
        buffer.write(text);
        marked.addAll(List.filled(text.length, correct));
      }

      void visit(XmlElement node, _RunStyle style) {
        final name = node.name.local;
        if (['pPr', 'rPr', 'sdtPr', 'del', 'instrText'].contains(name)) return;
        if (name == 'AlternateContent') {
          final selected = _child(node, 'Choice') ?? _child(node, 'Fallback');
          if (selected != null) visit(selected, style);
          return;
        }
        if (name == 'oMath' || name == 'oMathPara' || name == 'object') {
          add(_wordFormula(node) ?? _equation);
          return;
        }
        if (name == 'r') {
          final rPr = _child(node, 'rPr');
          final styleId = _attr(_child(rPr, 'rStyle'), 'val');
          final runBase = styleId == null ? style : namedStyle(styleId);
          style = styleOf(rPr, runBase);
        }
        switch (name) {
          case 't':
            add(node.innerText, style.marked);
            return;
          case 'tab':
            add('\t');
            return;
          case 'br':
          case 'cr':
            add('\n');
            return;
          case 'blip':
          case 'imagedata':
            add(picture(node));
            return;
        }
        for (final child in node.childElements) {
          visit(child, style);
        }
      }

      for (final child in p.childElements) {
        visit(child, base);
      }
      final text = buffer.toString();
      // Only parse inline labels when consecutive, or at the start of a line.
      final labels = RegExp(r'(?<!\S)(\*?\s*([A-Da-d])[.)]\s*\*?)')
          .allMatches(text)
          .toList();
      final validLabels =
          labels.length > 1 &&
          [
            for (var i = 1; i < labels.length; i++)
              labels[i][2]!.toUpperCase().codeUnitAt(0) ==
                  labels[i - 1][2]!.toUpperCase().codeUnitAt(0) + 1,
          ].every((v) => v);
      final out = StringBuffer();
      var cursor = 0;
      for (var i = 0; i < labels.length; i++) {
        final m = labels[i];
        if (!validLabels &&
            text.substring(0, m.start).trim().isNotEmpty &&
            text[m.start - 1] != '\n') {
          continue;
        }
        out.write(text.substring(cursor, m.start));
        if (m.start > 0 && validLabels) out.write('\n');
        final letterAt = m.start + m[0]!.indexOf(m[2]!);
        final end = i + 1 < labels.length ? labels[i + 1].start : text.length;
        final contentChars = [
          for (var j = m.end; j < end; j++)
            if (text[j].trim().isNotEmpty) j,
        ];
        if (!m[0]!.contains('*') &&
            (marked[letterAt] ||
                (contentChars.isNotEmpty &&
                    contentChars.every((j) => marked[j])))) {
          out.write('*');
        }
        out.write(m[0]);
        cursor = m.end;
      }
      out.write(text.substring(cursor));
      return out.toString();
    }

    // Use one ordered flow for reading questions and locating the end of them.
    // A layout table is a container: its paragraphs, nested tables and controls
    // stay in the flow. Only possible key tables retain their row structure.
    // Render each paragraph once, since rendering also records its pictures.
    Iterable<({String content, List<List<String>>? rows, bool inCell})>
    readBlocks(XmlElement parent) sync* {
      for (final block in _bodyBlocks(parent)) {
        if (block.name.local != 'tbl') {
          yield (
            content: block.name.local == 'p'
                ? paragraph(block)
                : (_wordFormula(block) ?? _equation),
            rows: null,
            inCell: parent != body,
          );
          continue;
        }
        final cells = [
          for (final row in _contentChildren(
            block,
          ).where((e) => e.name.local == 'tr'))
            [
              for (final cell in _contentChildren(
                row,
              ).where((e) => e.name.local == 'tc'))
                readBlocks(cell).toList(),
            ],
        ];
        final rows = [
          for (final row in cells)
            [
              for (final cell in row)
                cell.map((child) => child.content).join('\n').trim(),
            ],
        ];
        if (_readAnswerTable(rows, (_, _) {})) {
          yield (
            content: rows.expand((row) => row).join('\n'),
            rows: rows,
            inCell: parent != body,
          );
        } else {
          for (final row in cells) {
            for (final cell in row) {
              yield* cell;
            }
          }
        }
      }
    }

    final blocks = readBlocks(body).toList();
    final answerPair = RegExp(
      r'(\d+)\s*[.\-:)]?\s*([A-D])\b',
      caseSensitive: false,
    );
    // A layout cell may hold the whole exam or just its key. A column
    // label must not consume later questions: only accept a cell heading
    // immediately before a suffix of key tables or numbered answer pairs.
    final lastNonEmpty = blocks.lastIndexWhere(
      (b) => b.content.trim().isNotEmpty,
    );
    final beforeKey = blocks.lastIndexWhere((b) {
      if (b.rows != null || b.content.trim().isEmpty) return false;
      final rest = b.content.replaceAll(answerPair, '');
      return rest == b.content || RegExp(r'[^\s,;.|]').hasMatch(rest);
    });
    final lastContentBlock = blocks.lastIndexWhere((block) {
      final rows = block.rows;
      return block.content.trim().isNotEmpty &&
          (rows == null || !_hasAnswerTableHeading(rows));
    });
    final text = StringBuffer();
    bool followsCompleteQuestion() {
      final draft = parsePastedQuestions(text.toString()).lastOrNull?.draft;
      return draft != null &&
          !draft.missingContent &&
          draft.missingOptions.isEmpty;
    }

    final answers = <int, Set<int>>{};
    void answer(int n, int index) =>
        answers.putIfAbsent(n, () => {}).add(index);
    var answerSection = false;
    for (final (index, block) in blocks.indexed) {
      final rows = block.rows;
      if (rows == null) {
        final line = block.content;
        if (RegExp(
              r'^\s*(?:bảng\s+)?đáp\s*án\s*[:.]?\s*$',
              caseSensitive: false,
            ).hasMatch(line) &&
            (!block.inCell ||
                (index == beforeKey &&
                    index < lastNonEmpty &&
                    followsCompleteQuestion()))) {
          answerSection = true;
          continue;
        }
        if (answerSection) {
          for (final match in answerPair.allMatches(line)) {
            answer(int.parse(match[1]!), _letter(match[2]!));
          }
        } else {
          text.writeln(line);
        }
      } else {
        // Numeric/letter cells alone are also ordinary question data. A key
        // needs explicit answer context and must follow all four options.
        // Without a section heading, only a labelled table at the end qualifies.
        final keyContext =
            answerSection ||
            (index > lastContentBlock && _hasAnswerTableHeading(rows));
        if (!keyContext ||
            !followsCompleteQuestion() ||
            !_readAnswerTable(rows, answer)) {
          text.writeln(block.content);
        }
      }
    }

    final questions = <PastedQuestion>[];
    for (final q in parsePastedQuestions(text.toString())) {
      final problems = [...q.readProblems];
      String clean(String value) {
        if (value.contains(_equation)) {
          problems.add(
            const PasteProblem(PasteProblemKind.unsupportedEquation),
          );
        }
        if (value.contains(_badImage)) {
          problems.add(const PasteProblem(PasteProblemKind.unsupportedImage));
        }
        return value
            .replaceAll(_imageToken, '')
            .replaceAll(_equation, '')
            .replaceAll(_badImage, '')
            .trim();
      }

      String? image(String value) {
        final matches = _imageToken.allMatches(value).toList();
        if (matches.isEmpty) return null;
        // A field has one slot in the app: compose its pictures, in document
        // order, into one illustration when materializing the import.
        final names = [for (final m in matches) imageNames[int.parse(m[1]!)]];
        final key = names.join('|');
        images[key] = [for (final name in names) rawImages[name]!];
        return key;
      }

      final draft = q.draft;
      final content = clean(draft.content);
      final options = draft.options.map(clean).toList();
      final path = image(draft.content);
      final optionImages = draft.options.map(image).toList();
      final named = answers[q.number];
      var correct = draft.correctIndex;
      if (named != null) {
        if (named.length != 1 ||
            (correct != null && !named.contains(correct))) {
          correct = null;
          problems.add(const PasteProblem(PasteProblemKind.conflictingAnswer));
        } else if (!problems.any(
          (p) =>
              p.kind == PasteProblemKind.multipleCorrect ||
              p.kind == PasteProblemKind.conflictingAnswer,
        )) {
          correct = named.single;
        }
      }
      questions.add(
        PastedQuestion(
          number: q.number,
          draft: QuestionDraft(
            content: content,
            options: options,
            correctIndex: correct,
            imagePath: path,
            optionImages: optionImages,
          ),
          readProblems: problems.toSet().toList(),
        ),
      );
    }
    return DocxDocument(
      questions: List.unmodifiable(questions),
      images: Map.unmodifiable(images),
    );
  } on DocxException {
    rethrow;
  } catch (_) {
    throw const DocxException(DocxFailure.damaged);
  }
}

Iterable<XmlElement> _elements(XmlNode node, String name) =>
    node.descendants.whereType<XmlElement>().where((e) => e.name.local == name);
XmlElement? _child(XmlElement? node, String name) =>
    node?.childElements.where((e) => e.name.local == name).firstOrNull;
String? _attr(XmlElement? node, String name) =>
    node?.attributes.where((a) => a.name.local == name).firstOrNull?.value;
int _letter(String value) => value.toUpperCase().codeUnitAt(0) - 65;

/// The same control unwrapping applies to body blocks, table rows and cells.
Iterable<XmlElement> _contentChildren(XmlElement parent) sync* {
  for (final child in parent.childElements) {
    switch (child.name.local) {
      case 'sdt':
        final content = _child(child, 'sdtContent');
        if (content == null) throw const DocxException(DocxFailure.damaged);
        yield* _contentChildren(content);
      case 'customXml':
        yield* _contentChildren(child);
      default:
        yield child;
    }
  }
}

/// Yield whole paragraphs/tables to avoid reading their descendants twice.
Iterable<XmlElement> _bodyBlocks(XmlElement parent) sync* {
  for (final child in _contentChildren(parent)) {
    switch (child.name.local) {
      case 'p':
      case 'tbl':
      case 'oMath':
      case 'oMathPara':
      case 'object':
        yield child;
    }
  }
}

final _questionColumn = RegExp(r'^(câu|câu hỏi|stt)$', caseSensitive: false);
final _answerColumn = RegExp(r'^đáp\s*án$', caseSensitive: false);

bool _hasAnswerTableHeading(List<List<String>> rows) =>
    rows.isNotEmpty &&
    rows.first.length > 1 &&
    _questionColumn.hasMatch(rows.first.first) &&
    (_answerColumn.hasMatch(rows.first[1]) ||
        (rows.length > 1 &&
            rows[1].isNotEmpty &&
            _answerColumn.hasMatch(rows[1].first)));

bool _readAnswerTable(List<List<String>> rows, void Function(int, int) answer) {
  if (rows.isEmpty) return false;
  final first = rows.first;
  final hasHeader = first.isNotEmpty && _questionColumn.hasMatch(first.first);
  final letter = RegExp(r'^[A-D]$', caseSensitive: false);
  if (rows.length == 2 &&
      first.isNotEmpty &&
      rows[1].length == first.length &&
      first.every((s) => int.tryParse(s) != null) &&
      rows[1].every(letter.hasMatch)) {
    for (var i = 0; i < first.length; i++) {
      answer(int.parse(first[i]), _letter(rows[1][i]));
    }
    return true;
  }
  if (hasHeader &&
      rows.length == 2 &&
      first.length > 1 &&
      rows[1].length == first.length &&
      first.skip(1).every((s) => int.tryParse(s) != null) &&
      rows[1].skip(1).every(letter.hasMatch)) {
    for (var i = 1; i < first.length; i++) {
      answer(int.parse(first[i]), _letter(rows[1][i]));
    }
    return true;
  }
  final data = hasHeader ? rows.skip(1).toList() : rows;
  if (data.isNotEmpty &&
      data.every(
        (r) =>
            r.length == 2 &&
            int.tryParse(r[0]) != null &&
            letter.hasMatch(r[1]),
      )) {
    for (final r in data) {
      answer(int.parse(r[0]), _letter(r[1]));
    }
    return true;
  }
  return false;
}

class _RunStyle {
  const _RunStyle({
    this.bold = false,
    this.underline = false,
    this.red = false,
  });
  final bool bold;
  final bool underline;
  final bool red;
  bool get marked => bold || underline || red;
  _RunStyle copy({bool? bold, bool? underline, bool? red}) => _RunStyle(
    bold: bold ?? this.bold,
    underline: underline ?? this.underline,
    red: red ?? this.red,
  );
}

/// Only translate structured OMML with unambiguous operands. Plain runs
/// can contain linear Word notation, which is not necessarily TeX.
String? _wordFormula(XmlElement root) {
  var structured = false;
  String convert(XmlElement node) {
    final tag = node.name.local;
    final children = node.childElements
        .where((e) => e.name.local != 'rPr' && e.name.local != 'ctrlPr')
        .toList();
    String operand(int index, String name) {
      if (index >= children.length || children[index].name.local != name) {
        throw const FormatException();
      }
      return convert(children[index]);
    }

    switch (tag) {
      case 't':
        if (!RegExp(r'^[a-zA-Z0-9 +.,=()*/-]+$').hasMatch(node.innerText)) {
          throw const FormatException();
        }
        return node.innerText;
      case 'oMathPara':
      case 'oMath':
      case 'num':
      case 'den':
      case 'e':
      case 'sup':
      case 'sub':
      case 'deg':
      case 'r':
        final value = children.map(convert).join().trim();
        if (value.isEmpty && tag != 'deg') throw const FormatException();
        return value;
      case 'sSup':
      case 'sSub':
      case 'f':
      case 'rad':
        structured = true;
        if (children.firstOrNull?.name.local == '${tag}Pr') {
          final props = children.removeAt(0);
          if (props.childElements.any(
            (e) =>
                e.name.local != 'ctrlPr' &&
                !(tag == 'rad' && e.name.local == 'degHide'),
          )) {
            throw const FormatException();
          }
        }
        if (children.length != 2) throw const FormatException();
        if (tag == 'f') {
          return '\\frac{${operand(0, 'num')}}{${operand(1, 'den')}}';
        }
        if (tag == 'rad') {
          final degree = operand(0, 'deg');
          final index = degree.isEmpty ? '' : '[$degree]';
          return '\\sqrt$index{${operand(1, 'e')}}';
        }
        final base = operand(0, 'e');
        final grouped = base.length == 1 ? base : '{$base}';
        final script = tag == 'sSup' ? '^' : '_';
        final value = operand(1, tag == 'sSup' ? 'sup' : 'sub');
        return '$grouped$script{$value}';
      default:
        throw const FormatException();
    }
  }

  try {
    final tex = convert(root);
    return structured ? r'$' + tex + r'$' : null;
  } on FormatException {
    return null;
  }
}
