import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'log_level.dart';
import 'log_format.dart';

/// Centralized logging utility
///
/// Provides structured logging with levels, tags, and multiple output formats.
/// Configuration can be set via:
/// - `--dart-define=LOG_LEVEL=debug|info|warn|error`
/// - `--dart-define=LOG_FORMAT=pretty|json`
/// - `--dart-define=LOG_TAGS=Network,ChatWS,PrizeWheel` (comma-separated allowlist)
/// - Or via environment map (e.g., from dotenv)
///
/// Example usage:
/// ```dart
/// // Initialize (usually in main or bootstrap)
/// AppLog.init(dotenvMap: dotenv.env);
///
/// // Log messages
/// AppLog.d('Debug message', tag: 'MyFeature');
/// AppLog.i('Info message', tag: 'MyFeature', data: {'key': 'value'});
/// AppLog.w('Warning message', tag: 'MyFeature');
/// AppLog.e('Error message', tag: 'MyFeature', error: exception);
/// ```
class AppLog {
  static LogLevel _minLevel = kDebugMode ? LogLevel.debug : LogLevel.info;
  static LogFormat _format = LogFormat.pretty;
  static Set<String>? _allowedTags;
  static bool _initialized = false;

  /// Initialize logging configuration
  ///
  /// Reads from dart-define or dotenv, with dart-define taking precedence.
  /// [dotenvMap] should be passed from dotenv.env if dotenv is loaded.
  ///
  /// Parameters can also be passed explicitly:
  /// - [logLevel]: 'debug', 'info', 'warn', or 'error'
  /// - [logFormat]: 'pretty' or 'json'
  /// - [logTags]: comma-separated list of allowed tags (e.g., 'Network,ChatWS')
  static void init({
    String? logLevel,
    String? logFormat,
    String? logTags,
    Map<String, String>? dotenvMap,
  }) {
    // Read from dart-define first (from Platform.environment), then dotenv, then defaults
    final levelStr = logLevel ?? _getEnvVar('LOG_LEVEL', dotenvMap);
    final formatStr = logFormat ?? _getEnvVar('LOG_FORMAT', dotenvMap);
    final tagsStr = logTags ?? _getEnvVar('LOG_TAGS', dotenvMap);

    if (levelStr != null) {
      _minLevel = _parseLogLevel(levelStr);
    }

    if (formatStr != null) {
      _format =
          formatStr.toLowerCase() == 'json' ? LogFormat.json : LogFormat.pretty;
    }

    if (tagsStr != null) {
      if (tagsStr.isEmpty) {
        // Empty string explicitly clears tags
        _allowedTags = null;
      } else {
        _allowedTags = tagsStr
            .split(',')
            .map((t) => t.trim())
            .where((t) => t.isNotEmpty)
            .toSet();
      }
    }

    _initialized = true;
  }

  /// Get current log level
  static LogLevel get minLevel => _minLevel;

  /// Get current log format
  static LogFormat get format => _format;

  /// Get allowed tags (null means all tags allowed)
  static Set<String>? get allowedTags => _allowedTags;

  /// Check if logging is initialized
  static bool get isInitialized => _initialized;

  static String? _getEnvVar(String key, Map<String, String>? dotenvMap) {
    // Try dart-define first (from Platform.environment) - highest precedence
    final dartDefine = Platform.environment[key];
    if (dartDefine != null && dartDefine.isNotEmpty) return dartDefine;

    // Try dotenv if provided
    if (dotenvMap != null) {
      final dotenvValue = dotenvMap[key];
      if (dotenvValue != null && dotenvValue.isNotEmpty) return dotenvValue;
    }

    return null;
  }

  static LogLevel _parseLogLevel(String level) {
    switch (level.toLowerCase()) {
      case 'debug':
        return LogLevel.debug;
      case 'info':
        return LogLevel.info;
      case 'warn':
      case 'warning':
        return LogLevel.warn;
      case 'error':
        return LogLevel.error;
      default:
        return LogLevel.info;
    }
  }

  static bool _shouldLog(LogLevel level, String? tag) {
    if (!_initialized) {
      // Auto-initialize with defaults if not explicitly initialized
      init();
    }

    // Check level
    if (level.value < _minLevel.value) {
      return false;
    }

    // Check tag filter
    if (_allowedTags != null && tag != null) {
      return _allowedTags!.contains(tag);
    }

    return true;
  }

  /// Log a debug message
  static void d(
    String message, {
    String? tag,
    Map<String, dynamic>? data,
    Object? error,
    StackTrace? stackTrace,
  }) {
    _log(
      LogLevel.debug,
      message,
      tag: tag,
      data: data,
      error: error,
      stackTrace: stackTrace,
    );
  }

  /// Log an info message
  static void i(
    String message, {
    String? tag,
    Map<String, dynamic>? data,
    Object? error,
    StackTrace? stackTrace,
  }) {
    _log(
      LogLevel.info,
      message,
      tag: tag,
      data: data,
      error: error,
      stackTrace: stackTrace,
    );
  }

  /// Log a warning message
  static void w(
    String message, {
    String? tag,
    Map<String, dynamic>? data,
    Object? error,
    StackTrace? stackTrace,
  }) {
    _log(
      LogLevel.warn,
      message,
      tag: tag,
      data: data,
      error: error,
      stackTrace: stackTrace,
    );
  }

  /// Log an error message
  static void e(
    String message, {
    String? tag,
    Map<String, dynamic>? data,
    Object? error,
    StackTrace? stackTrace,
  }) {
    _log(
      LogLevel.error,
      message,
      tag: tag,
      data: data,
      error: error,
      stackTrace: stackTrace,
    );
  }

  static void _log(
    LogLevel level,
    String message, {
    String? tag,
    Map<String, dynamic>? data,
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (!_shouldLog(level, tag)) {
      return;
    }

    if (_format == LogFormat.json) {
      _logJson(
        level,
        message,
        tag: tag,
        data: data,
        error: error,
        stackTrace: stackTrace,
      );
    } else {
      _logPretty(
        level,
        message,
        tag: tag,
        data: data,
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  static void _logPretty(
    LogLevel level,
    String message, {
    String? tag,
    Map<String, dynamic>? data,
    Object? error,
    StackTrace? stackTrace,
  }) {
    final now = DateTime.now();
    final timeStr = '${now.hour.toString().padLeft(2, '0')}:'
        '${now.minute.toString().padLeft(2, '0')}:'
        '${now.second.toString().padLeft(2, '0')}.'
        '${now.millisecond.toString().padLeft(3, '0')}';

    final levelStr = level.name.toUpperCase().padRight(5);
    final tagStr = tag != null ? '[$tag]' : '';
    final prefix = '$timeStr  $levelStr  $tagStr'.trimRight();

    final buffer = StringBuffer('$prefix $message');

    if (error != null) {
      buffer.write(' | Error: $error');
    }

    final output = buffer.toString();

    // Use both developer.log (for IDE) and print (for terminal visibility)
    if (kDebugMode) {
      // Log to IDE debug console
      developer.log(
        output,
        name: tag ?? 'App',
        level: level.value,
        error: error,
        stackTrace: stackTrace,
      );

      // Also print to terminal for visibility
      // ignore: avoid_print
      print(output);

      // Print formatted data on a new line if present
      if (data != null && data.isNotEmpty) {
        final formattedData = _formatData(data);
        // Add tag prefix to data output for clarity
        final tagPrefix = tag != null ? '[$tag] ' : '';
        // ignore: avoid_print
        print('$tagPrefix$formattedData');
      }

      if (error != null && stackTrace != null) {
        // ignore: avoid_print
        print('Error: $error');
        // ignore: avoid_print
        print(stackTrace);
      }
    } else {
      // In release, just print (developer.log may be stripped)
      // ignore: avoid_print
      print(output);

      // Print formatted data on a new line if present
      if (data != null && data.isNotEmpty) {
        final formattedData = _formatData(data);
        // Add tag prefix to data output for clarity
        final tagPrefix = tag != null ? '[$tag] ' : '';
        // ignore: avoid_print
        print('$tagPrefix$formattedData');
      }

      if (error != null && stackTrace != null) {
        // ignore: avoid_print
        print('Error: $error');
        // ignore: avoid_print
        print(stackTrace);
      }
    }
  }

  static void _logJson(
    LogLevel level,
    String message, {
    String? tag,
    Map<String, dynamic>? data,
    Object? error,
    StackTrace? stackTrace,
  }) {
    final now = DateTime.now().toUtc();
    final timestamp = now.toIso8601String();

    final json = <String, dynamic>{
      'ts': timestamp,
      'level': level.name,
      'msg': message,
    };

    if (tag != null) {
      json['tag'] = tag;
    }

    if (data != null && data.isNotEmpty) {
      json['data'] = data;
    }

    if (error != null) {
      json['error'] = error.toString();
    }

    if (stackTrace != null) {
      json['stackTrace'] = stackTrace.toString();
    }

    // Output as single-line JSON
    // ignore: avoid_print
    print(_encodeJson(json));
  }

  static String _formatData(Map<String, dynamic> data) {
    try {
      // Use pretty-printed JSON when in pretty format mode
      if (_format == LogFormat.pretty) {
        const encoder = JsonEncoder.withIndent('  ');
        return encoder.convert(data);
      } else {
        // Use compact format for JSON mode
        return _encodeJson(data);
      }
    } catch (_) {
      // Fallback to current encoding method if JSON encoding fails
      return _encodeJson(data);
    }
  }

  static String _encodeJson(Map<String, dynamic> json) {
    // Simple JSON encoding for common types
    // For complex objects, fall back to toString
    final buffer = StringBuffer();
    _encodeValue(json, buffer);
    return buffer.toString();
  }

  static void _encodeValue(dynamic value, StringBuffer buffer) {
    if (value == null) {
      buffer.write('null');
    } else if (value is String) {
      buffer.write('"${value.replaceAll('"', '\\"').replaceAll('\n', '\\n')}"');
    } else if (value is num || value is bool) {
      buffer.write(value.toString());
    } else if (value is Map) {
      buffer.write('{');
      final entries = value.entries.toList();
      for (var i = 0; i < entries.length; i++) {
        if (i > 0) buffer.write(',');
        buffer.write('"${entries[i].key}":');
        _encodeValue(entries[i].value, buffer);
      }
      buffer.write('}');
    } else if (value is List) {
      buffer.write('[');
      for (var i = 0; i < value.length; i++) {
        if (i > 0) buffer.write(',');
        _encodeValue(value[i], buffer);
      }
      buffer.write(']');
    } else {
      buffer.write('"${value.toString().replaceAll('"', '\\"')}"');
    }
  }
}
