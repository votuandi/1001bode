import 'package:omr/omr.dart';

void main() {
  final sheet12Mp = generateSyntheticArucoSheet(
    width: 4000,
    height: 3000,
    markerIds: const [0, 1, 2, 3],
    markerSize: 300,
    margin: 120,
  );
  for (var i = 1; i <= 3; i++) {
    final result = detectArucoMarkers(sheet12Mp);
    print(
      'Run $i: ${result.markers.length} markers '
      '(${result.markers.map((m) => m.id).join(', ')}) '
      'in ${result.elapsedMs} ms (${result.imageWidth}x${result.imageHeight})',
    );
  }
}
