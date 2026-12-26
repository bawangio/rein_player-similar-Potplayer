import 'dart:async';
import 'dart:io';

class SubtitleFileAutoReloader {
  SubtitleFileAutoReloader({
    required this.onFileChanged,
    required this.onError,
    this.debounceDuration = const Duration(milliseconds: 350),
  });

  final Future<void> Function() onFileChanged;
  final void Function(Object error) onError;
  final Duration debounceDuration;
  final Map<String, StreamSubscription<FileSystemEvent>> _subscriptions = {};
  final Set<String> _watchedPaths = {};
  Timer? _debounceTimer;
  bool _disposed = false;

  Future<void> watch(Iterable<String> paths) async {
    if (_disposed) return;
    await _cancelSubscriptions();
    _watchedPaths
      ..clear()
      ..addAll(paths.map((path) => File(path).absolute.path));
    if (_watchedPaths.isEmpty) return;

    final directories =
        _watchedPaths.map((path) => File(path).parent.path).toSet();
    for (final directoryPath in directories) {
      final directory = Directory(directoryPath);
      if (!await directory.exists()) {
        throw FileSystemException(
          'Subtitle folder does not exist.',
          directoryPath,
        );
      }

      final subscription = directory.watch().listen(
            _onFileSystemEvent,
            onError: (Object error) => onError(error),
          );
      _subscriptions[directoryPath] = subscription;
    }
  }

  void _onFileSystemEvent(FileSystemEvent event) {
    if (!_watchedPaths.contains(File(event.path).absolute.path)) return;
    _debounceTimer?.cancel();
    _debounceTimer = Timer(debounceDuration, () {
      unawaited(_reload());
    });
  }

  Future<void> _reload() async {
    try {
      await onFileChanged();
    } catch (error) {
      onError(error);
    }
  }

  Future<void> _cancelSubscriptions() async {
    _debounceTimer?.cancel();
    _debounceTimer = null;
    final subscriptions = _subscriptions.values.toList();
    _subscriptions.clear();
    await Future.wait(
        subscriptions.map((subscription) => subscription.cancel()));
  }

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    _watchedPaths.clear();
    await _cancelSubscriptions();
  }
}
