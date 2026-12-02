abstract class AppLogger {
  const AppLogger();

  factory AppLogger.noop() => const _NoopAppLogger();

  void info(String message, {Map<String, Object?> context = const {}});
  void warning(String message, {Map<String, Object?> context = const {}});
  void error(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    Map<String, Object?> context = const {},
  });
}

class _NoopAppLogger extends AppLogger {
  const _NoopAppLogger();

  @override
  void error(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    Map<String, Object?> context = const {},
  }) {}

  @override
  void info(String message, {Map<String, Object?> context = const {}}) {}

  @override
  void warning(String message, {Map<String, Object?> context = const {}}) {}
}
