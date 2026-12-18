# shuffler

Trộn đề cho 1001 bộ đề (US-16). Thuần Dart, không import Flutter.

```dart
final result = generateVariants(examSet, 24, 101, baseSeed: seed);
// result.variants: mỗi mã đề có questionOrder, optionOrders, answerKey, seed
// result.warnings: LOW_DIVERSITY khi đề quá ngắn so với số mã
```

- PRNG Mulberry32 có seed (`Prng`), không dùng `Random()` hay giờ máy.
- Câu `keepPosition` đứng yên; câu `lockOptionOrder` giữ A–D và giữ chữ đáp án.
- Chuỗi chữ cái đúng cân bằng (mỗi chữ khoảng n/4), không quá 3 chữ liên tiếp.
- Mã đề trùng quá 35% vị trí (cùng câu hoặc cùng chữ) với mã trước thì sinh lại,
  tối đa 50 lần, rồi giữ bản ít trùng nhất và cảnh báo.
- Lưu cả mã đề; không tính lại từ seed khi chấm hay in.

```bash
dart test                         # toàn bộ
dart test --tags property         # property test trên 1.000 bộ đề
dart run tool/shuffle_demo.dart --questions 40 --variants 8 --seed 1
```
