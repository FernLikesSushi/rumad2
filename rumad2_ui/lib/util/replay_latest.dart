import 'dart:async';

/// A broadcast [StreamController] that remembers the latest value and
/// replays it to each new subscriber before forwarding live events.
///
/// Useful when a provider or page may subscribe after the producer has
/// already emitted its initial value (otherwise that first event is lost
/// on a plain broadcast stream).
class ReplayLatestController<T> {
  final _controller = StreamController<T>.broadcast();
  T? _latest;

  T? get latest => _latest;

  bool get isClosed => _controller.isClosed;

  /// Stores [value] as the latest and forwards it to current listeners.
  void add(T value) {
    _latest = value;
    _controller.add(value);
  }

  void addError(Object error, [StackTrace? stackTrace]) =>
      _controller.addError(error, stackTrace);

  /// Forgets the cached value; subsequent subscribers won't get a replay
  /// until the next [add].
  void clearLatest() => _latest = null;

  Future<void> close() => _controller.close();

  /// Stream that first emits the cached value (if any) to each new
  /// subscriber, then every subsequent event.
  Stream<T> get stream => Stream.multi((controller) {
    final last = _latest;
    if (last != null) controller.add(last);
    final sub = _controller.stream.listen(
      controller.add,
      onError: controller.addError,
      onDone: controller.close,
    );
    controller.onCancel = sub.cancel;
  });
}
