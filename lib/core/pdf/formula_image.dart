import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_math_fork/flutter_math.dart';

/// Only these values cross into the PDF isolate. Dimensions are in points.
typedef FormulaImage = ({
  Uint8List png,
  double width,
  double height,
  double descent,
});
typedef FormulaImages = Map<(double, String), FormulaImage>;

class _Boundary extends RenderRepaintBoundary {
  late double descent;
  @override
  void performLayout() {
    super.performLayout();
    descent =
        size.height - child!.getDistanceToBaseline(TextBaseline.alphabetic)!;
  }
}

/// The offscreen view only hosts the layer. Measure the entire expression
/// independently of its viewport before choosing a bitmap resolution.
class _FormulaHost extends RenderProxyBox {
  _FormulaHost(RenderBox boundary) : super(boundary);

  @override
  void performLayout() {
    child!.layout(const BoxConstraints(), parentUsesSize: true);
    size = constraints.constrain(child!.size);
  }
}

/// Lay out with the bundled KaTeX fonts at up to 360 dpi.
Future<FormulaImage> rasterFormula(String tex, double size) async {
  final boundary = _Boundary();
  final pipeline = PipelineOwner();
  final view = RenderView(
    view: WidgetsBinding.instance.platformDispatcher.views.first,
    configuration: const ViewConfiguration(
      logicalConstraints: BoxConstraints.tightFor(width: 4096, height: 1024),
      physicalConstraints: BoxConstraints.tightFor(width: 4096, height: 1024),
    ),
    child: RenderPositionedBox(child: _FormulaHost(boundary)),
  );
  pipeline.rootNode = view;
  view.prepareInitialFrame();
  final focus = FocusManager();
  final owner = BuildOwner(focusManager: focus);
  var failed = false;
  final root = RenderObjectToWidgetAdapter<RenderBox>(
    container: boundary,
    child: MediaQuery(
      data: const MediaQueryData(),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Padding(
          padding: EdgeInsets.all(size / 10),
          child: Math.tex(
            tex,
            textStyle: TextStyle(
              inherit: false,
              fontSize: size,
              color: const ui.Color(0xff000000),
            ),
            onErrorFallback: (_) {
              failed = true;
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    ),
  ).attachToRenderTree(owner);
  try {
    owner.buildScope(root);
    owner.finalizeTree();
    pipeline.flushLayout();
    if (failed || !boundary.size.isFinite || boundary.size.isEmpty) {
      throw const FormatException('Invalid formula');
    }
    pipeline.flushCompositingBits();
    pipeline.flushPaint();
    // Limit bitmap allocation, never the expression's logical dimensions.
    // The page fits both axes using those same dimensions and baseline.
    final ratio = (4096 / boundary.size.longestSide).clamp(0.0, 5.0);
    final image = await boundary.toImage(pixelRatio: ratio);
    try {
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      return (
        png: bytes!.buffer.asUint8List(),
        width: boundary.size.width,
        height: boundary.size.height,
        descent: boundary.descent,
      );
    } finally {
      image.dispose();
    }
  } finally {
    RenderObjectToWidgetAdapter<RenderBox>(container: boundary)
        .attachToRenderTree(owner, root);
    owner.buildScope(root);
    owner.finalizeTree();
    pipeline.rootNode = null;
    view.dispose();
    boundary.dispose();
    focus.dispose();
    pipeline.dispose();
  }
}
