import 'package:logger/logger.dart';

class AppLogger {
  static final Logger _logger = Logger(
    printer: PrettyPrinter(
      methodCount: 2,
      errorMethodCount: 8,
      lineLength: 120,
      colors: true,
      printEmojis: true,
      dateTimeFormat: DateTimeFormat.onlyTimeAndSinceStart,
    ),
  );

  // Debug level logging
  static void debug(String message, [dynamic error, StackTrace? stackTrace]) {
    _logger.d(message, error: error, stackTrace: stackTrace);
  }

  // Info level logging
  static void info(String message, [dynamic error, StackTrace? stackTrace]) {
    _logger.i(message, error: error, stackTrace: stackTrace);
  }

  // Warning level logging
  static void warning(String message, [dynamic error, StackTrace? stackTrace]) {
    _logger.w(message, error: error, stackTrace: stackTrace);
  }

  // Error level logging
  static void error(String message, [dynamic error, StackTrace? stackTrace]) {
    _logger.e(message, error: error, stackTrace: stackTrace);
  }

  // Fatal level logging
  static void fatal(String message, [dynamic error, StackTrace? stackTrace]) {
    _logger.f(message, error: error, stackTrace: stackTrace);
  }

  // Specific logging methods for different app areas
  static void auth(String action, [dynamic data]) {
    info('🔐 AUTH: $action', data);
  }

  static void leads(String action, [dynamic data]) {
    info('📋 LEADS: $action', data);
  }

  static void network(String action, [dynamic data]) {
    info('🌐 NETWORK: $action', data);
  }

  static void database(String action, [dynamic data]) {
    info('💾 DATABASE: $action', data);
  }

  static void ui(String action, [dynamic data]) {
    debug('🎨 UI: $action', data);
  }

  static void navigation(String action, [dynamic data]) {
    info('🧭 NAVIGATION: $action', data);
  }

  static void reports(String action, [dynamic data]) {
    info('📊 REPORTS: $action', data);
  }
}
