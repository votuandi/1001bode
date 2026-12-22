import 'package:flutter_math_fork/tex.dart';

/// Even parts are prose, odd parts are inline TeX.
List<String> formulaParts(String text) => text.split(r'$');

bool validFormulas(String text) {
  if (!text.contains(r'$')) return true;
  final parts = formulaParts(text);
  if (parts.length.isEven) return false;
  for (var i = 1; i < parts.length; i += 2) {
    if (parts[i].trim().isEmpty) return false;
    try {
      TexParser(parts[i], const TexParserSettings()).parse();
    } on Object {
      // The parser can also throw on partially typed commands.
      return false;
    }
  }
  return true;
}
