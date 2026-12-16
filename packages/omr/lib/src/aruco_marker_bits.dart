/// Bảng bit của dictionary ArUco `DICT_4X4_50` (OpenCV), để vẽ marker lên PDF
/// mà không cần OpenCV ở bộ vẽ.
///
/// Mỗi giá trị là 16 bit của vùng 4×4 bên trong, đọc theo hàng từ trên xuống,
/// trái sang phải, bit cao trước; bit 1 là ô đen. Bảng sinh từ
/// `arucoGenerateImageMarker(DICT_4X4_50, id, 6, 1)`; test
/// `aruco_marker_bits_test.dart` so lại với OpenCV cho mọi ID.
abstract final class ArucoDict4x4 {
  /// Số ô mỗi cạnh của marker, gồm một ô viền đen mỗi phía.
  static const int gridSize = 6;

  static const int _dataSize = 4;

  static const List<int> _codes = [
    0x4acd, 0xf065, 0xccd2, 0x66b9, 0xab61, 0x8632, 0x61d1, 0x3b0d, //
    0x0125, 0x30a9, 0x066e, 0xee58, 0xf148, 0xd5f0, 0xdb4e, 0xd9c1, //
    0xb99a, 0x99ff, 0x93a1, 0x8950, 0x7974, 0x4fd4, 0x332a, 0x227d, //
    0x01b8, 0x6b8e, 0x531b, 0x5aab, 0xdedc, 0xcb90, 0xbbea, 0xa84d, //
    0x6130, 0x0f34, 0xf751, 0xf6d6, 0xe78a, 0xfb00, 0xf209, 0xe3a5, //
    0xe8e7, 0xd5d7, 0xcd73, 0xc74d, 0xdb17, 0xd114, 0xd2c0, 0xb49b, //
    0xafd1, 0xafec,
  ];

  static int get markerCount => _codes.length;

  /// Lưới [gridSize]×[gridSize] của marker [id]: `cells[hàng][cột]` là `true`
  /// khi ô đó đen. Hàng 0 ở trên.
  static List<List<bool>> cells(int id) {
    RangeError.checkValueInInterval(id, 0, _codes.length - 1, 'id');
    final code = _codes[id];
    return [
      for (var r = 0; r < gridSize; r++)
        [
          for (var c = 0; c < gridSize; c++)
            if (r == 0 || c == 0 || r == gridSize - 1 || c == gridSize - 1)
              true
            else
              (code >>
                          (_dataSize * _dataSize -
                              1 -
                              ((r - 1) * _dataSize + (c - 1)))) &
                      1 ==
                  1,
        ],
    ];
  }
}
