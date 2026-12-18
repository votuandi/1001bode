import 'dart:async';

/// Saves after typing pauses for [delay], and right away on [flush].
///
/// Saves never overlap: each one starts after the previous one finished, so
/// the first save of a new question (an insert) is done before the next one
/// (an update) begins. [save] reads the latest state when it runs.
class Autosaver {
  Autosaver({
    required this.save,
    this.delay = const Duration(milliseconds: 500),
    this.onSaved,
    this.onError,
  });

  /// Writes the latest state.
  final Future<void> Function() save;
  final Duration delay;
  final void Function()? onSaved;
  final void Function(Object error)? onError;

  Timer? _timer;
  var _dirty = false;
  Future<void> _last = Future.value();

  /// A change is waiting to be saved.
  bool get isDirty => _dirty;

  /// Marks a change and (re)starts the [delay] countdown.
  void schedule() {
    _dirty = true;
    _timer?.cancel();
    _timer = Timer(delay, () => unawaited(flush()));
  }

  /// Saves now if anything changed; completes when every save so far is done.
  Future<void> flush() {
    _timer?.cancel();
    _timer = null;
    if (_dirty) {
      _dirty = false;
      _last = _last.then((_) async {
        try {
          await save();
          onSaved?.call();
        } catch (error) {
          _dirty = true;
          onError?.call(error);
        }
      });
    }
    return _last;
  }

  /// Stops the countdown; call [flush] first to keep the last change.
  void dispose() {
    _timer?.cancel();
    _timer = null;
  }
}
