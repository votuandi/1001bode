import 'dart:convert';

import 'sheet_layout/sheet_constants.dart';
import 'sheet_layout/sheet_constants_v2.dart';
import 'sheet_layout/sheet_layout.dart';

/// Loại lỗi khi tạo hoặc đọc nội dung QR của phiếu.
enum SheetQrErrorKind {
  /// Sai số trường phân tách bằng `|` của phiên bản phiếu đó.
  malformed,

  /// Không bắt đầu bằng `1001` (QR không phải của ứng dụng).
  wrongPrefix,
  unsupportedVersion,
  invalidShortId,
  invalidVariantCode,
  invalidQuestionCount,

  /// Checksum không khớp: đọc sai hoặc QR bị sửa.
  checksumMismatch,
}

class SheetQrPayloadException implements Exception {
  const SheetQrPayloadException(this.kind, this.input);

  final SheetQrErrorKind kind;

  /// Giá trị bị từ chối (trường hoặc cả chuỗi QR).
  final String input;

  @override
  String toString() => 'SheetQrPayloadException(${kind.name}): $input';
}

/// CRC-16/CCITT-FALSE (đa thức 0x1021, khởi tạo 0xFFFF) của [body] mã hoá
/// UTF-8, trả về 4 chữ số hex in hoa. Dùng chung cho bộ vẽ phiếu và bộ chấm.
String sheetQrChecksum(String body) {
  var crc = 0xFFFF;
  for (final byte in utf8.encode(body)) {
    crc ^= byte << 8;
    for (var i = 0; i < 8; i++) {
      crc = (crc & 0x8000) != 0 ? ((crc << 1) ^ 0x1021) : (crc << 1);
      crc &= 0xFFFF;
    }
  }
  return crc.toRadixString(16).toUpperCase().padLeft(4, '0');
}

/// `true` khi [text] là QR phiếu hợp lệ, kể cả checksum.
bool verifySheetQrChecksum(String text) {
  try {
    SheetQrPayload.decode(text);
    return true;
  } on SheetQrPayloadException {
    return false;
  }
}

/// Nội dung QR trên phiếu trả lời:
///
/// - v1: `1001|v1|<short_id>|<mã đề>|<số câu>|<checksum>`
/// - v2: `1001|v2|<short_id>|<mã đề>|<phần I>|<phần II>|<phần III>|<checksum>`
///
/// Checksum là [sheetQrChecksum] của phần trước dấu `|` cuối cùng.
class SheetQrPayload {
  /// Phiếu v1. Ném [SheetQrPayloadException] khi một trường không ghi được
  /// lên phiếu; [version] khác 1 bị từ chối (phiếu v2 dùng
  /// [SheetQrPayload.threeParts]).
  factory SheetQrPayload({
    required String shortId,
    required String variantCode,
    required int questionCount,
    int version = SheetV1.version,
  }) {
    if (version != SheetV1.version) {
      throw SheetQrPayloadException(
        SheetQrErrorKind.unsupportedVersion,
        '$version',
      );
    }
    _checkIds(shortId, variantCode);
    if (questionCount < SheetV1.minQuestions ||
        questionCount > SheetV1.maxQuestions) {
      throw SheetQrPayloadException(
        SheetQrErrorKind.invalidQuestionCount,
        '$questionCount',
      );
    }
    return SheetQrPayload._(version, shortId, variantCode, questionCount, null);
  }

  /// Phiếu v2 có số câu từng phần [partCounts].
  factory SheetQrPayload.threeParts({
    required String shortId,
    required String variantCode,
    required SheetPartCounts partCounts,
  }) {
    _checkIds(shortId, variantCode);
    try {
      partCounts.check();
    } on SheetLayoutException {
      throw SheetQrPayloadException(
        SheetQrErrorKind.invalidQuestionCount,
        '$partCounts',
      );
    }
    return SheetQrPayload._(
      SheetV2.version,
      shortId,
      variantCode,
      partCounts.total,
      partCounts,
    );
  }

  const SheetQrPayload._(
    this.version,
    this.shortId,
    this.variantCode,
    this.questionCount,
    this.partCounts,
  );

  /// Đọc chuỗi QR; ném [SheetQrPayloadException] khi sai định dạng, sai
  /// phiên bản hoặc sai checksum. Không bao giờ đoán giá trị.
  factory SheetQrPayload.decode(String text) {
    final parts = text.split(separator);
    if (parts.length < _minFieldCount) {
      throw SheetQrPayloadException(SheetQrErrorKind.malformed, text);
    }
    if (parts[0] != prefix) {
      throw SheetQrPayloadException(SheetQrErrorKind.wrongPrefix, text);
    }
    final versionMatch = _versionPattern.firstMatch(parts[1]);
    final version = versionMatch == null
        ? null
        : int.tryParse(versionMatch.group(1)!);
    final countFields = switch (version) {
      SheetV1.version => 1,
      SheetV2.version => SheetPart.values.length,
      _ => throw SheetQrPayloadException(
        SheetQrErrorKind.unsupportedVersion,
        parts[1],
      ),
    };
    if (parts.length != _countFieldStart + countFields + 1) {
      throw SheetQrPayloadException(SheetQrErrorKind.malformed, text);
    }
    final body = parts.sublist(0, parts.length - 1).join(separator);
    if (parts.last != sheetQrChecksum(body)) {
      throw SheetQrPayloadException(SheetQrErrorKind.checksumMismatch, text);
    }
    final counts = [
      for (final field in parts.sublist(_countFieldStart, parts.length - 1))
        _parseCount(field),
    ];
    return version == SheetV1.version
        ? SheetQrPayload(
            shortId: parts[2],
            variantCode: parts[3],
            questionCount: counts.single,
          )
        : SheetQrPayload.threeParts(
            shortId: parts[2],
            variantCode: parts[3],
            partCounts: SheetPartCounts(
              multipleChoice: counts[0],
              trueFalse: counts[1],
              shortAnswer: counts[2],
            ),
          );
  }

  static void _checkIds(String shortId, String variantCode) {
    if (!isValidShortId(shortId)) {
      throw SheetQrPayloadException(SheetQrErrorKind.invalidShortId, shortId);
    }
    if (variantCode.isNotEmpty && !isValidVariantCode(variantCode)) {
      throw SheetQrPayloadException(
        SheetQrErrorKind.invalidVariantCode,
        variantCode,
      );
    }
  }

  static int _parseCount(String field) {
    final count = _countPattern.hasMatch(field) ? int.tryParse(field) : null;
    if (count == null) {
      throw SheetQrPayloadException(
        SheetQrErrorKind.invalidQuestionCount,
        field,
      );
    }
    return count;
  }

  static const prefix = '1001';
  static const separator = '|';

  /// Trường số câu đầu tiên, sau tiền tố, phiên bản, short_id và mã đề.
  static const _countFieldStart = 4;

  /// Ít trường nhất của mọi phiên bản (v1).
  static const _minFieldCount = 6;

  static final _shortIdPattern = RegExp(r'^[A-Z0-9]{6}$');
  static final _variantCodePattern = RegExp(
    '^[0-9]{1,${SheetV1.variantCodeColumns}}\$',
  );

  /// 6 ký tự A–Z hoặc 0–9.
  static bool isValidShortId(String value) => _shortIdPattern.hasMatch(value);

  /// 1 đến [SheetV1.variantCodeColumns] chữ số.
  static bool isValidVariantCode(String value) =>
      _variantCodePattern.hasMatch(value);

  static final _versionPattern = RegExp(r'^v([1-9][0-9]*)$');
  static final _countPattern = RegExp(r'^(0|[1-9][0-9]*)$');

  /// Phiên bản layout phiếu (`v1`, `v2` trong QR).
  final int version;

  /// Mã ngắn 6 ký tự A–Z, 0–9 của bộ đề.
  final String shortId;

  /// Trường rỗng (vẫn có trong checksum) dành cho phiếu dùng chung.
  bool get isShared => variantCode.isEmpty;

  /// Mã đề 1–3 chữ số, hoặc rỗng khi học sinh phải tự tô.
  final String variantCode;

  /// Tổng số câu trên phiếu.
  final int questionCount;

  /// Số câu từng phần; null ở phiếu v1.
  final SheetPartCounts? partCounts;

  /// Số câu từng phần ở mọi phiên bản: phiếu v1 chỉ có phần I.
  SheetPartCounts get counts =>
      partCounts ?? SheetPartCounts(multipleChoice: questionCount);

  /// Bố cục của phiếu mang QR này.
  SheetLayout get layout => partCounts == null
      ? layoutFor(questionCount: questionCount, version: version)
      : layoutForParts(partCounts!);

  String get _body => [
    prefix,
    'v$version',
    shortId,
    variantCode,
    if (partCounts case final counts?)
      for (final part in SheetPart.values) '${counts.of(part)}'
    else
      '$questionCount',
  ].join(separator);

  String get checksum => sheetQrChecksum(_body);

  /// Chuỗi đầy đủ để vẽ vào QR.
  String encode() => '$_body$separator$checksum';

  @override
  bool operator ==(Object other) =>
      other is SheetQrPayload &&
      other.version == version &&
      other.shortId == shortId &&
      other.variantCode == variantCode &&
      other.questionCount == questionCount &&
      other.partCounts == partCounts;

  @override
  int get hashCode =>
      Object.hash(version, shortId, variantCode, questionCount, partCounts);

  @override
  String toString() => 'SheetQrPayload(${encode()})';
}
