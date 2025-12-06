import 'package:logger/logger.dart';
import '../services/toast_service.dart';

class AppLogger {
  static final Logger _logger = Logger(
    printer: PrettyPrinter(
      methodCount: 2,
      errorMethodCount: 8,
      lineLength: 120,
      colors: true,
      printEmojis: true,
      printTime: true,
    ),
  );

  static void debug(String message, [Object? error, StackTrace? stackTrace]) {
    _logger.d(message, error: error, stackTrace: stackTrace);
  }

  static void info(String message, [Object? error, StackTrace? stackTrace]) {
    _logger.i(message, error: error, stackTrace: stackTrace);
  }

  static void warning(String message, [Object? error, StackTrace? stackTrace]) {
    _logger.w(message, error: error, stackTrace: stackTrace);
  }

  static void error(
    String message, [
    Object? error,
    StackTrace? stackTrace,
    bool showToast = false,
  ]) {
    _logger.e(message, error: error, stackTrace: stackTrace);
    if (showToast) {
      ToastService.error(message);
    }
  }

  static void fatal(
    String message, [
    Object? error,
    StackTrace? stackTrace,
    bool showToast = true,
  ]) {
    _logger.f(message, error: error, stackTrace: stackTrace);
    if (showToast) {
      ToastService.error('Critical Error: $message');
    }
  }
}
