import 'package:omr/omr.dart';
import 'package:test/test.dart';

void main() {
  group('sheetQrChecksum', () {
    test('là CRC-16/CCITT-FALSE, 4 chữ số hex in hoa', () {
      // Vector chuẩn của CRC-16/CCITT-FALSE.
      expect(sheetQrChecksum('123456789'), '29B1');
      expect(sheetQrChecksum(''), 'FFFF');
    });
  });

  group('SheetQrPayload.encode', () {
    test('đúng định dạng 1001|v1|<short_id>|<mã đề>|<số câu>|<checksum>', () {
      final payload = SheetQrPayload(
        shortId: 'ABC123',
        variantCode: '101',
        questionCount: 40,
      );
      final text = payload.encode();
      expect(text, startsWith('1001|v1|ABC123|101|40|'));
      final parts = text.split('|');
      expect(parts, hasLength(6));
      expect(parts.last, sheetQrChecksum('1001|v1|ABC123|101|40'));
      expect(parts.last, matches(RegExp(r'^[0-9A-F]{4}$')));
    });

    test('mã hoá rồi giải mã ra đúng giá trị', () {
      for (final (id, code, n) in [
        ('ABC123', '101', 40),
        ('ZZZZZZ', '9', 1),
        ('000000', '999', 60),
      ]) {
        final decoded = SheetQrPayload.decode(
          SheetQrPayload(
            shortId: id,
            variantCode: code,
            questionCount: n,
          ).encode(),
        );
        expect(decoded.shortId, id);
        expect(decoded.variantCode, code);
        expect(decoded.questionCount, n);
        expect(decoded.version, 1);
      }
    });

    test('từ chối giá trị không ghi được lên phiếu', () {
      Matcher fails(SheetQrErrorKind kind) => throwsA(
        isA<SheetQrPayloadException>().having((e) => e.kind, 'kind', kind),
      );
      expect(
        () =>
            SheetQrPayload(shortId: 'abc', variantCode: '1', questionCount: 1),
        fails(SheetQrErrorKind.invalidShortId),
      );
      expect(
        () => SheetQrPayload(
          shortId: 'AB|123',
          variantCode: '1',
          questionCount: 1,
        ),
        fails(SheetQrErrorKind.invalidShortId),
      );
      expect(
        () => SheetQrPayload(
          shortId: 'ABC123',
          variantCode: '1000',
          questionCount: 1,
        ),
        fails(SheetQrErrorKind.invalidVariantCode),
      );
      expect(
        () => SheetQrPayload(
          shortId: 'ABC123',
          variantCode: '1a',
          questionCount: 1,
        ),
        fails(SheetQrErrorKind.invalidVariantCode),
      );
      expect(
        () => SheetQrPayload(
          shortId: 'ABC123',
          variantCode: '101',
          questionCount: 61,
        ),
        fails(SheetQrErrorKind.invalidQuestionCount),
      );
      expect(
        () => SheetQrPayload(
          shortId: 'ABC123',
          variantCode: '101',
          questionCount: 0,
        ),
        fails(SheetQrErrorKind.invalidQuestionCount),
      );
      expect(
        () => SheetQrPayload(
          shortId: 'ABC123',
          variantCode: '101',
          questionCount: 40,
          version: 2,
        ),
        fails(SheetQrErrorKind.unsupportedVersion),
      );
    });
  });

  test('kiểm từng trường cho form nhập', () {
    expect(SheetQrPayload.isValidShortId('ABC123'), isTrue);
    expect(SheetQrPayload.isValidShortId('ABC12'), isFalse);
    expect(SheetQrPayload.isValidShortId('abc123'), isFalse);
    expect(SheetQrPayload.isValidVariantCode('101'), isTrue);
    expect(SheetQrPayload.isValidVariantCode(''), isFalse);
    expect(SheetQrPayload.isValidVariantCode('1011'), isFalse);
  });

  group('SheetQrPayload.decode', () {
    final valid = SheetQrPayload(
      shortId: 'ABC123',
      variantCode: '101',
      questionCount: 40,
    ).encode();

    Matcher fails(SheetQrErrorKind kind) => throwsA(
      isA<SheetQrPayloadException>().having((e) => e.kind, 'kind', kind),
    );

    test('checksum sai (đọc nhầm một ký tự) bị chặn', () {
      final tampered = valid.replaceFirst('|101|', '|102|');
      expect(
        () => SheetQrPayload.decode(tampered),
        fails(SheetQrErrorKind.checksumMismatch),
      );
      expect(verifySheetQrChecksum(tampered), isFalse);
      expect(verifySheetQrChecksum(valid), isTrue);
    });

    test('mọi thay đổi một ký tự đều bị phát hiện', () {
      const alphabet = '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZv|';
      for (var i = 0; i < valid.length; i++) {
        for (final ch in alphabet.split('')) {
          if (ch == valid[i]) continue;
          final mutated = valid.replaceRange(i, i + 1, ch);
          expect(
            () => SheetQrPayload.decode(mutated),
            throwsA(isA<SheetQrPayloadException>()),
            reason: mutated,
          );
        }
      }
    });

    test('QR của ứng dụng khác hoặc sai số trường bị từ chối', () {
      expect(
        () => SheetQrPayload.decode('https://example.com'),
        fails(SheetQrErrorKind.malformed),
      );
      expect(
        () => SheetQrPayload.decode(''),
        fails(SheetQrErrorKind.malformed),
      );
      expect(
        () => SheetQrPayload.decode('1002|v1|ABC123|101|40|0000'),
        fails(SheetQrErrorKind.wrongPrefix),
      );
      expect(
        () => SheetQrPayload.decode('1001|v1|ABC123|101|40'),
        fails(SheetQrErrorKind.malformed),
      );
    });

    test('phiên bản lạ bị từ chối trước khi kiểm checksum', () {
      final body = '1001|v9|ABC123|101|40';
      expect(
        () => SheetQrPayload.decode('$body|${sheetQrChecksum(body)}'),
        fails(SheetQrErrorKind.unsupportedVersion),
      );
    });

    test('số vượt int64 bị từ chối bằng SheetQrPayloadException', () {
      const huge = '99999999999999999999999';
      final badVersion = '1001|v$huge|ABC123|101|40';
      final badCount = '1001|v1|ABC123|101|$huge';
      expect(
        () =>
            SheetQrPayload.decode('$badVersion|${sheetQrChecksum(badVersion)}'),
        fails(SheetQrErrorKind.unsupportedVersion),
      );
      expect(
        () => SheetQrPayload.decode('$badCount|${sheetQrChecksum(badCount)}'),
        fails(SheetQrErrorKind.invalidQuestionCount),
      );
      expect(verifySheetQrChecksum('$badVersion|0000'), isFalse);
      expect(
        verifySheetQrChecksum('$badCount|${sheetQrChecksum(badCount)}'),
        isFalse,
      );
    });

    test('số câu không phải số nguyên chuẩn bị từ chối', () {
      for (final n in ['040', '+40', '4 0', '']) {
        final body = '1001|v1|ABC123|101|$n';
        expect(
          () => SheetQrPayload.decode('$body|${sheetQrChecksum(body)}'),
          fails(SheetQrErrorKind.invalidQuestionCount),
          reason: n,
        );
      }
    });
  });

  group('US-55-AC4: QR v2', () {
    const parts = SheetPartCounts(
      multipleChoice: 12,
      trueFalse: 4,
      shortAnswer: 6,
    );
    SheetQrPayload payload([SheetPartCounts counts = parts]) =>
        SheetQrPayload.threeParts(
          shortId: 'ABC123',
          variantCode: '101',
          partCounts: counts,
        );
    Matcher fails(SheetQrErrorKind kind) => throwsA(
      isA<SheetQrPayloadException>().having((e) => e.kind, 'kind', kind),
    );
    String sign(String body) => '$body|${sheetQrChecksum(body)}';

    test('mang phiên bản v2 và số câu từng phần, có checksum', () {
      final text = payload().encode();
      expect(text, sign('1001|v2|ABC123|101|12|4|6'));
      expect(verifySheetQrChecksum(text), isTrue);
    });

    test('đọc ngược đúng short_id, mã đề, số câu từng phần', () {
      for (final counts in const [
        parts,
        SheetPartCounts(multipleChoice: 40, trueFalse: 8, shortAnswer: 6),
        SheetPartCounts(trueFalse: 1),
        SheetPartCounts(multipleChoice: 18, shortAnswer: 6),
      ]) {
        for (final code in ['101', '7', '']) {
          final original = SheetQrPayload.threeParts(
            shortId: 'ZZ00ZZ',
            variantCode: code,
            partCounts: counts,
          );
          final decoded = SheetQrPayload.decode(original.encode());
          expect(decoded, original);
          expect(decoded.version, 2);
          expect(decoded.shortId, 'ZZ00ZZ');
          expect(decoded.variantCode, code);
          expect(decoded.partCounts, counts);
          expect(decoded.questionCount, counts.total);
        }
      }
    });

    test('QR v1 vẫn đọc được và không có số câu từng phần', () {
      final v1 = SheetQrPayload.decode(sign('1001|v1|ABC123|101|40'));
      expect(v1.version, 1);
      expect(v1.questionCount, 40);
      expect(v1.partCounts, isNull);
      expect(v1, isNot(payload()));
    });

    test('mọi thay đổi một ký tự đều bị phát hiện', () {
      final valid = payload().encode();
      for (var i = 0; i < valid.length; i++) {
        for (final ch in '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZv|'.split('')) {
          if (ch == valid[i]) continue;
          expect(
            () => SheetQrPayload.decode(valid.replaceRange(i, i + 1, ch)),
            throwsA(isA<SheetQrPayloadException>()),
          );
        }
      }
    });

    test('số trường không khớp phiên bản bị từ chối dù checksum đúng', () {
      expect(
        () => SheetQrPayload.decode(sign('1001|v2|ABC123|101|40')),
        fails(SheetQrErrorKind.malformed),
      );
      expect(
        () => SheetQrPayload.decode(sign('1001|v1|ABC123|101|12|4|6')),
        fails(SheetQrErrorKind.malformed),
      );
    });

    test('số câu từng phần ngoài giới hạn bị từ chối', () {
      for (final counts in ['41|8|6', '40|9|6', '40|8|7', '0|0|0', '012|4|6']) {
        expect(
          () => SheetQrPayload.decode(sign('1001|v2|ABC123|101|$counts')),
          fails(SheetQrErrorKind.invalidQuestionCount),
          reason: counts,
        );
      }
      expect(
        () => payload(const SheetPartCounts()),
        fails(SheetQrErrorKind.invalidQuestionCount),
      );
    });
  });
}
