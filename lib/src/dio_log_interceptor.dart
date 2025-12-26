import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'app_log.dart';

/// Enhanced Dio interceptor that logs detailed request/response information using AppLog
///
/// This provides comprehensive logging including:
/// - Request: method, URL, headers, body, query parameters
/// - Response: status code, headers, body, duration
/// - Errors: error details, status codes, error bodies
///
/// All logging respects AppLog configuration and supports both pretty and JSON output modes.
/// Logging only occurs when `kDebugMode` is true or when explicitly enabled.
class DioLogInterceptor extends Interceptor {
  DioLogInterceptor({
    this.requestHeader = true,
    this.requestBody = true,
    this.responseHeader = true,
    this.responseBody = true,
    this.logErrors = true,
    this.maxBodyLength = 1000,
    this.enableInReleaseMode = false,
  });

  /// Whether to log request headers
  final bool requestHeader;

  /// Whether to log request body
  final bool requestBody;

  /// Whether to log response headers
  final bool responseHeader;

  /// Whether to log response body
  final bool responseBody;

  /// Whether to log errors
  final bool logErrors;

  /// Maximum length for logged body content (longer content will be truncated)
  final int maxBodyLength;

  /// Enable logging in release mode (default: false, only logs in debug mode)
  final bool enableInReleaseMode;

  bool get _shouldLog => kDebugMode || enableInReleaseMode;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (!_shouldLog) {
      handler.next(options);
      return;
    }

    // Track request start time for duration calculation
    options.extra['_mutlu_log_start_time'] = DateTime.now();

    final method = options.method;
    final uri = options.uri.toString();

    final data = <String, dynamic>{
      'method': method,
      'uri': uri,
    };

    // Add headers if enabled
    if (requestHeader && options.headers.isNotEmpty) {
      data['headers'] = _sanitizeHeaders(options.headers);
    }

    // Add query parameters if present
    if (options.queryParameters.isNotEmpty) {
      data['query_params'] = options.queryParameters;
    }

    // Add request body if enabled
    if (requestBody && options.data != null) {
      data['body'] = _formatRequestBody(options.data);
    }

    AppLog.d(
      'HTTP Request: $method $uri',
      tag: 'Network',
      data: data,
    );

    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (!_shouldLog) {
      handler.next(response);
      return;
    }

    final statusCode = response.statusCode ?? 0;
    final method = response.requestOptions.method;
    final uri = response.requestOptions.uri.toString();

    // Calculate duration from start time
    Duration? duration;
    final startTime =
        response.requestOptions.extra['_mutlu_log_start_time'] as DateTime?;
    if (startTime != null) {
      duration = DateTime.now().difference(startTime);
    }

    final data = <String, dynamic>{
      'status': statusCode,
      'method': method,
      'uri': uri,
    };

    if (duration != null) {
      data['duration_ms'] = duration.inMilliseconds;
    }

    // Add response headers if enabled
    if (responseHeader && response.headers.map.isNotEmpty) {
      data['headers'] = _sanitizeHeaders(response.headers.map);
    }

    // Add response body if enabled
    if (responseBody && response.data != null) {
      data['body'] = _formatResponseBody(response.data);
    }

    final message =
        'HTTP Response: $method $uri → $statusCode${duration != null ? ' (${duration.inMilliseconds}ms)' : ''}';

    // Log at appropriate level based on status code
    if (statusCode >= 500) {
      AppLog.e(message, tag: 'Network', data: data);
    } else if (statusCode >= 400) {
      AppLog.w(message, tag: 'Network', data: data);
    } else {
      AppLog.i(message, tag: 'Network', data: data);
    }

    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (!_shouldLog || !logErrors) {
      handler.next(err);
      return;
    }

    final method = err.requestOptions.method;
    final uri = err.requestOptions.uri.toString();
    final statusCode = err.response?.statusCode;

    // Calculate duration if available
    Duration? duration;
    final startTime =
        err.requestOptions.extra['_mutlu_log_start_time'] as DateTime?;
    if (startTime != null) {
      duration = DateTime.now().difference(startTime);
    }

    final data = <String, dynamic>{
      'method': method,
      'uri': uri,
      'error_type': err.type.toString(),
    };

    if (statusCode != null) {
      data['status'] = statusCode;
    }

    if (duration != null) {
      data['duration_ms'] = duration.inMilliseconds;
    }

    if (err.message != null) {
      data['message'] = err.message;
    }

    // Add error response body if available
    if (err.response?.data != null) {
      data['error_body'] = _formatResponseBody(err.response!.data);
    }

    AppLog.e(
      'HTTP Error: $method $uri${statusCode != null ? ' → $statusCode' : ''}',
      tag: 'Network',
      data: data,
      error: err,
      stackTrace: err.stackTrace,
    );

    handler.next(err);
  }

  /// Format request body for logging
  dynamic _formatRequestBody(dynamic body) {
    if (body == null) return null;

    if (body is FormData) {
      return {
        'type': 'FormData',
        'fields': body.fields.map((e) => '${e.key}=${e.value}').toList(),
        'files': body.files
            .map((e) => '${e.key}=${e.value.filename ?? 'unnamed'}')
            .toList(),
      };
    }

    if (body is String) {
      return _truncate(body);
    }

    if (body is Map || body is List) {
      return _truncateData(body);
    }

    return body.toString();
  }

  /// Format response body for logging
  dynamic _formatResponseBody(dynamic body) {
    if (body == null) return null;

    if (body is String) {
      return _truncate(body);
    }

    if (body is Map || body is List) {
      return _truncateData(body);
    }

    return body.toString();
  }

  /// Truncate string to max length
  String _truncate(String str) {
    if (str.length <= maxBodyLength) return str;
    return '${str.substring(0, maxBodyLength)}... (truncated ${str.length - maxBodyLength} chars)';
  }

  /// Truncate complex data structures
  dynamic _truncateData(dynamic data) {
    if (data is Map) {
      if (data.length > 50) {
        return 'Map with ${data.length} keys (truncated for brevity)';
      }
      return data;
    }

    if (data is List) {
      if (data.length > 50) {
        return 'List with ${data.length} items (truncated for brevity)';
      }
      return data;
    }

    return data;
  }

  /// Sanitize headers to remove sensitive information
  Map<String, dynamic> _sanitizeHeaders(Map<String, dynamic> headers) {
    final sanitized = <String, dynamic>{};
    final sensitiveKeys = [
      'authorization',
      'cookie',
      'set-cookie',
      'x-api-key',
      'api-key',
      'token',
    ];

    for (final entry in headers.entries) {
      final key = entry.key.toLowerCase();
      if (sensitiveKeys.contains(key)) {
        sanitized[entry.key] = '***REDACTED***';
      } else {
        sanitized[entry.key] = entry.value;
      }
    }

    return sanitized;
  }
}

