import 'dart:convert';

import 'sheet_layout/sheet_constants.dart';
import 'sheet_layout/sheet_layout.dart';

/// Loại lỗi khi tạo hoặc đọc nội dung QR của phiếu.
enum SheetQrErrorKind {
  /// Không đủ 6 trường phân tách bằng `|`.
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
/// `1001|v<phiên bản layout>|<short_id>|<mã đề>|<số câu>|<checksum>`.
///
/// Checksum là [sheetQrChecksum] của phần trước dấu `|` cuối cùng.
class SheetQrPayload {
  /// Ném [SheetQrPayloadException] khi một trường không ghi được lên phiếu
  /// phiên bản [version].
  factory SheetQrPayload({
    required String shortId,
    required String variantCode,
    required int questionCount,
    int version = SheetV1.version,
  }) {
    if (!SheetLayout.supportedVersions.contains(version)) {
      throw SheetQrPayloadException(
        SheetQrErrorKind.unsupportedVersion,
        '$version',
      );
    }
    if (!isValidShortId(shortId)) {
      throw SheetQrPayloadException(SheetQrErrorKind.invalidShortId, shortId);
    }
    if (variantCode.isNotEmpty && !isValidVariantCode(variantCode)) {
      throw SheetQrPayloadException(
        SheetQrErrorKind.invalidVariantCode,
        variantCode,
      );
    }
    if (questionCount < SheetV1.minQuestions ||
        questionCount > SheetV1.maxQuestions) {
      throw SheetQrPayloadException(
        SheetQrErrorKind.invalidQuestionCount,
        '$questionCount',
      );
    }
    return SheetQrPayload._(version, shortId, variantCode, questionCount);
  }

  const SheetQrPayload._(
    this.version,
    this.shortId,
    this.variantCode,
    this.questionCount,
  );

  /// Đọc chuỗi QR; ném [SheetQrPayloadException] khi sai định dạng, sai
  /// phiên bản hoặc sai checksum. Không bao giờ đoán giá trị.
  factory SheetQrPayload.decode(String text) {
    final parts = text.split(separator);
    if (parts.length != _fieldCount) {
      throw SheetQrPayloadException(SheetQrErrorKind.malformed, text);
    }
    if (parts[0] != prefix) {
      throw SheetQrPayloadException(SheetQrErrorKind.wrongPrefix, text);
    }
    final versionMatch = _versionPattern.firstMatch(parts[1]);
    final version = versionMatch == null
        ? null
        : int.tryParse(versionMatch.group(1)!);
    if (version == null || !SheetLayout.supportedVersions.contains(version)) {
      throw SheetQrPayloadException(
        SheetQrErrorKind.unsupportedVersion,
        parts[1],
      );
    }
    final body = parts.sublist(0, _fieldCount - 1).join(separator);
    if (parts.last != sheetQrChecksum(body)) {
      throw SheetQrPayloadException(SheetQrErrorKind.checksumMismatch, text);
    }
    final questionCount = _questionCountPattern.hasMatch(parts[4])
        ? int.tryParse(parts[4])
        : null;
    if (questionCount == null) {
      throw SheetQrPayloadException(
        SheetQrErrorKind.invalidQuestionCount,
        parts[4],
      );
    }
    return SheetQrPayload(
      version: version,
      shortId: parts[2],
      variantCode: parts[3],
      questionCount: questionCount,
    );
  }

  static const prefix = '1001';
  static const separator = '|';
  static const _fieldCount = 6;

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
  static final _questionCountPattern = RegExp(r'^[1-9][0-9]*$');

  /// Phiên bản layout phiếu (`v1` trong QR).
  final int version;

  /// Mã ngắn 6 ký tự A–Z, 0–9 của bộ đề.
  final String shortId;

  /// Trường rỗng (vẫn có trong checksum) dành cho phiếu dùng chung.
  bool get isShared => variantCode.isEmpty;

  /// Mã đề 1–3 chữ số, hoặc rỗng khi học sinh phải tự tô.
  final String variantCode;
  final int questionCount;

  String get _body => [
    prefix,
    'v$version',
    shortId,
    variantCode,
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
      other.questionCount == questionCount;

  @override
  int get hashCode => Object.hash(version, shortId, variantCode, questionCount);

  @override
  String toString() => 'SheetQrPayload(${encode()})';
}
