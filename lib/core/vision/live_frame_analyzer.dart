import 'dart:async';
import 'dart:isolate';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omr/omr.dart';

/// Phân tích khung xem trước camera ngoài isolate giao diện (US-23).
abstract interface class LiveFrameAnalyzer {
  /// Phân tích [frame]. Lỗi của một khung trả về `null` để nơi gọi bỏ khung
  /// đó; không bao giờ làm rơi app.
  Future<FrameAnalysis?> analyze(LumaFrame frame);

  /// Dừng isolate. Gọi khi rời màn camera.
  Future<void> close();
}

/// Tạo bộ phân tích cho một phiên camera.
typedef LiveFrameAnalyzerFactory = Future<LiveFrameAnalyzer> Function();

/// Một isolate sống suốt phiên camera: không tạo isolate mới cho mỗi khung
/// (tốn thời gian và bộ nhớ khi chạy 8 khung/giây trong nhiều phút). Byte
/// khung chuyển sang bằng [TransferableTypedData]: chép một lần khỏi bộ
/// đệm camera, bên isolate nhận dùng thẳng.
class IsolateLiveFrameAnalyzer implements LiveFrameAnalyzer {
  IsolateLiveFrameAnalyzer._(this._isolate, this._requests, this._responses);

  final Isolate _isolate;
  final SendPort _requests;
  final ReceivePort _responses;
  final _pending = <int, Completer<FrameAnalysis?>>{};
  var _nextId = 0;
  var _closed = false;

  static Future<LiveFrameAnalyzer> spawn() async {
    final responses = ReceivePort();
    final isolate = await Isolate.spawn(
      _worker,
      responses.sendPort,
      debugName: 'live-frame-analyzer',
      errorsAreFatal: false,
    );
    final ready = Completer<SendPort>();
    IsolateLiveFrameAnalyzer? self;
    responses.listen((message) {
      switch (message) {
        case final SendPort port:
          ready.complete(port);
        case (final int id, final FrameAnalysis? result):
          self?._pending.remove(id)?.complete(result);
      }
    });
    return self = IsolateLiveFrameAnalyzer._(
      isolate,
      await ready.future,
      responses,
    );
  }

  @override
  Future<FrameAnalysis?> analyze(LumaFrame frame) {
    if (_closed) return Future.value();
    final id = _nextId++;
    final completer = Completer<FrameAnalysis?>();
    _pending[id] = completer;
    _requests.send((
      id,
      TransferableTypedData.fromList([frame.bytes]),
      frame.width,
      frame.height,
      frame.rowStride,
    ));
    return completer.future;
  }

  @override
  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    _isolate.kill(priority: Isolate.immediate);
    _responses.close();
    for (final c in _pending.values) {
      c.complete();
    }
    _pending.clear();
  }

  static void _worker(SendPort replies) {
    final requests = ReceivePort();
    replies.send(requests.sendPort);
    requests.listen((message) {
      final (
        int id,
        TransferableTypedData data,
        int width,
        int height,
        int stride,
      ) = message as (int, TransferableTypedData, int, int, int);
      FrameAnalysis? result;
      try {
        result = analyzeLumaFrame(
          LumaFrame(
            bytes: data.materialize().asUint8List(),
            width: width,
            height: height,
            rowStride: stride,
          ),
        );
      } on Object {
        // Khung lỗi bị bỏ; không ghi log (khung là ảnh phiếu, quy tắc 7).
        result = null;
      }
      replies.send((id, result));
    });
  }
}

/// Bộ phân tích khung (ghi đè được trong test).
final liveFrameAnalyzerFactoryProvider = Provider<LiveFrameAnalyzerFactory>(
  (ref) => IsolateLiveFrameAnalyzer.spawn,
);
