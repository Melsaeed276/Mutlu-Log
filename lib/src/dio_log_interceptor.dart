import 'dart:convert';
import 'dart:typed_data';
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
    this.requestHeader = false,
    this.requestBody = true,
    this.responseHeader = false,
    this.responseBody = true,
    this.logErrors = true,
    this.showSummaryOfBody = false,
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

  /// Whether to show only a summary of the response body instead of the full content
  /// When false (default), the full body is printed. When true, only a summary is shown.
  final bool showSummaryOfBody;

  /// Enable logging in release mode (default: false, only logs in debug mode)
  final bool enableInReleaseMode;

  //Tag for logging
  final String tag = 'Network - API';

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

    // Log the main request line with URL prominently
    AppLog.d(
      'HTTP Request: $method $uri',
      tag: tag,
    );

    // Log request body separately if it exists and is enabled
    if (requestBody && options.data != null) {
      try {
        String bodyStr;
        if (options.data is Map || options.data is List) {
          bodyStr = const JsonEncoder.withIndent('  ').convert(options.data);
        } else if (options.data is FormData) {
          final formData = options.data as FormData;
          bodyStr = 'FormData:\n';
          if (formData.fields.isNotEmpty) {
            bodyStr += '  Fields:\n';
            for (final field in formData.fields) {
              bodyStr += '    ${field.key}: ${field.value}\n';
            }
          }
          if (formData.files.isNotEmpty) {
            bodyStr += '  Files:\n';
            for (final file in formData.files) {
              bodyStr += '    ${file.key}: ${file.value.filename ?? 'unnamed'}\n';
            }
          }
        } else if (options.data is String) {
          bodyStr = options.data as String;
          // Try to parse and pretty-print if it's JSON
          try {
            final json = jsonDecode(bodyStr);
            bodyStr = const JsonEncoder.withIndent('  ').convert(json);
          } catch (_) {
            // Not JSON, use as-is
          }
        } else {
          bodyStr = options.data.toString();
        }

        AppLog.d(
          'Request Body:',
          tag: tag,
        );
        // Print body directly without JSON wrapping
        final tagPrefix = '[Network] ';
        // ignore: avoid_print
        print('$tagPrefix$bodyStr');
      } catch (e) {
        AppLog.w(
          'Failed to format request body',
          tag: tag,
          error: e,
        );
      }
    }

    // Log additional request details (headers, query params) if needed
    final additionalData = <String, dynamic>{};
    if (requestHeader && options.headers.isNotEmpty) {
      additionalData['headers'] = _sanitizeHeaders(options.headers);
    }
    if (options.queryParameters.isNotEmpty) {
      additionalData['query_params'] = options.queryParameters;
    }
    if (additionalData.isNotEmpty) {
      AppLog.d(
        'Request Details:',
        tag: tag,
        data: additionalData,
      );
    }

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

    // Log main response line
    final message = 'HTTP Response: $method $uri → $statusCode';
    
    // Log at appropriate level based on status code
    if (statusCode >= 500) {
      AppLog.e(message, tag: tag);
    } else if (statusCode >= 400) {
      AppLog.w(message, tag: tag);
    } else {
      AppLog.i(message, tag: tag);
    }

    // Check if this is an image request
    final isImage = _isImageRequest(response);

    // Detect and log list count if applicable (Postman-style)
    // Skip for images since they're binary data
    if (!isImage && responseBody && response.data != null) {
      final listInfo = _detectListCount(response.data);
      if (listInfo != null) {
        final count = listInfo['count'] as int;
 
        final type = listInfo['type'] as String;
        
        String countMessage;
        if (type == 'direct_list') {
          countMessage = 'Response contains $count items';
        } else {
          countMessage = 'Response contains $count items';
        }
        
        AppLog.i(
          'Response Summary: $countMessage',
          tag: tag,
        );
      }
    }

    // Log duration prominently
    if (duration != null) {
      AppLog.i(
        'Duration: ${duration.inMilliseconds}ms',
        tag: tag,
      );
    }

    // Log response body with nicely formatted JSON
    // Skip for images to avoid logging binary data
    if (!isImage && responseBody && response.data != null) {
      try {
        final bodyStr = showSummaryOfBody
            ? _formatResponseBodySummary(response.data)
            : _formatResponseBodyPretty(response.data);
        
        // Only log if body string is not empty
        if (bodyStr.isNotEmpty) {
          // Split long bodies into chunks to ensure they're all logged
          // Some logging systems have limits on message length
          const chunkSize = 8000; // Characters per chunk
          
          if (bodyStr.length <= chunkSize) {
            // Small body - log directly
            AppLog.d(
              bodyStr,
              tag: tag,
            );
          } else {
            // Large body - split into chunks
            AppLog.d(
              'Response Body (${bodyStr.length} chars, split into chunks):',
              tag: tag,
            );
            
            for (int i = 0; i < bodyStr.length; i += chunkSize) {
              final end = (i + chunkSize < bodyStr.length) ? i + chunkSize : bodyStr.length;
              final chunk = bodyStr.substring(i, end);
              final chunkNum = (i ~/ chunkSize) + 1;
              final totalChunks = (bodyStr.length / chunkSize).ceil();
              
              AppLog.d(
                '[Chunk $chunkNum/$totalChunks]\n$chunk',
                tag: tag,
              );
            }
          }
        }
      } catch (e, stackTrace) {
        // If formatting fails, log the error
        AppLog.e(
          'Failed to format response body',
          tag: tag,
          error: e,
          stackTrace: stackTrace,
        );
      }
    }

    // Log additional response details (headers) if enabled
    if (responseHeader && response.headers.map.isNotEmpty) {
      AppLog.d(
        'Response Headers:',
        tag: tag,
        data: {'headers': _sanitizeHeaders(response.headers.map)},
      );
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
      tag: tag,
      data: data,
      error: err,
      stackTrace: err.stackTrace,
    );

    handler.next(err);
  }

  /// Check if the response is for an image request
  /// Returns true if Content-Type header indicates an image or URL has an image extension
  bool _isImageRequest(Response response) {
    // Check Content-Type header first (most reliable)
    final contentType = response.headers.value('content-type');
    if (contentType != null) {
      final contentTypeLower = contentType.toLowerCase();
      if (contentTypeLower.startsWith('image/')) {
        return true;
      }
    }

    // Fallback: check URL extension
    final uri = response.requestOptions.uri;
    final path = uri.path.toLowerCase();
    final imageExtensions = [
      '.jpeg',
      '.jpg',
      '.png',
      '.gif',
      '.webp',
      '.svg',
      '.bmp',
      '.ico',
    ];

    for (final ext in imageExtensions) {
      if (path.endsWith(ext)) {
        return true;
      }
    }

    return false;
  }

  /// Detect if response contains a list and return count information
  /// Returns a map with 'count' and 'path' keys if a list is found, null otherwise
  Map<String, dynamic>? _detectListCount(dynamic data) {
    if (data == null) return null;

    // Check if data is directly a List
    if (data is List) {
      return {
        'count': data.length,
        'path': 'root',
        'type': 'direct_list',
      };
    }

    // Check if data is a Map with common list patterns
    if (data is Map) {
      final commonListKeys = ['data', 'items', 'results', 'records', 'list'];
      
      for (final key in commonListKeys) {
        if (data.containsKey(key)) {
          final value = data[key];
          if (value is List) {
            return {
              'count': value.length,
              'path': key,
              'type': 'nested_list',
            };
          }
        }
      }
    }

    return null;
  }

  /// Format response body for logging with pretty JSON
  String _formatResponseBodyPretty(dynamic body) {
    if (body == null) return 'null';

    try {
      // Handle bytes/Uint8List (common on physical devices)
      if (body is Uint8List || body is List<int>) {
        // Try to decode as UTF-8 string first
        try {
          final decoded = utf8.decode(body is Uint8List ? body : Uint8List.fromList(body));
          // Try to parse as JSON
          try {
            final json = jsonDecode(decoded);
            return const JsonEncoder.withIndent('  ').convert(json);
          } catch (_) {
            // Not JSON, return as string
            return decoded;
          }
        } catch (_) {
          // Not valid UTF-8, return binary info
          final length = body is Uint8List 
              ? body.length 
              : (body as List).length;
          return '<Binary data: $length bytes>';
        }
      } else if (body is Map || body is List) {
        // Convert to JSON with pretty formatting - no truncation
        return const JsonEncoder.withIndent('  ').convert(body);
      } else if (body is String) {
        // Handle empty string
        if (body.isEmpty) {
          return '<Empty response>';
        }
        // Try to parse as JSON and pretty-print if valid
        try {
          final json = jsonDecode(body);
          return const JsonEncoder.withIndent('  ').convert(json);
        } catch (_) {
          // Not JSON, return as-is
          return body;
        }
      } else {
        final str = body.toString();
        // Check if toString() returned something meaningful
        if (str.isEmpty || str.startsWith('Instance of')) {
          return '<Non-serializable data: ${body.runtimeType}>';
        }
        return str;
      }
    } catch (e) {
      return 'Error formatting body: $e';
    }
  }

  /// Format response body as a summary (structure, sizes, key names, etc.)
  String _formatResponseBodySummary(dynamic body) {
    if (body == null) {
      return 'null';
    }

    try {
      if (body is Map) {
        final keys = body.keys.toList();
        final keyCount = keys.length;
        final keyPreview = keys.take(20).join(', ');
        final keySuffix = keyCount > 20 ? ' ... (${keyCount - 20} more)' : '';
        
        // Try to estimate size by converting to JSON string
        String sizeEstimate = 'unknown';
        try {
          final jsonStr = const JsonEncoder().convert(body);
          final sizeInBytes = utf8.encode(jsonStr).length;
          if (sizeInBytes < 1024) {
            sizeEstimate = '$sizeInBytes bytes';
          } else if (sizeInBytes < 1024 * 1024) {
            sizeEstimate = '${(sizeInBytes / 1024).toStringAsFixed(1)} KB';
          } else {
            sizeEstimate = '${(sizeInBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
          }
        } catch (_) {
          // Size estimation failed, use count only
        }
        
        return 'Map with $keyCount keys\n'
            'Keys: $keyPreview$keySuffix\n'
            'Size: ~$sizeEstimate';
      } else if (body is List) {
        final itemCount = body.length;
        String itemTypeInfo = '';
        if (itemCount > 0) {
          final firstItem = body[0];
          itemTypeInfo = ' (${firstItem.runtimeType})';
        }
        
        // Try to estimate size
        String sizeEstimate = 'unknown';
        try {
          final jsonStr = const JsonEncoder().convert(body);
          final sizeInBytes = utf8.encode(jsonStr).length;
          if (sizeInBytes < 1024) {
            sizeEstimate = '$sizeInBytes bytes';
          } else if (sizeInBytes < 1024 * 1024) {
            sizeEstimate = '${(sizeInBytes / 1024).toStringAsFixed(1)} KB';
          } else {
            sizeEstimate = '${(sizeInBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
          }
        } catch (_) {
          // Size estimation failed, use count only
        }
        
        return 'List with $itemCount items$itemTypeInfo\n'
            'Size: ~$sizeEstimate';
      } else if (body is String) {
        final length = body.length;
        final preview = length > 100 ? body.substring(0, 100) : body;
        final previewSuffix = length > 100 ? '...' : '';
        
        String sizeInfo = '';
        if (length < 1024) {
          sizeInfo = '$length bytes';
        } else if (length < 1024 * 1024) {
          sizeInfo = '${(length / 1024).toStringAsFixed(1)} KB';
        } else {
          sizeInfo = '${(length / (1024 * 1024)).toStringAsFixed(1)} MB';
        }
        
        return 'String with $length characters ($sizeInfo)\n'
            'Preview: $preview$previewSuffix';
      } else if (body is Uint8List || body is List<int>) {
        final length = body is Uint8List ? body.length : (body as List).length;
        String sizeInfo = '';
        if (length < 1024) {
          sizeInfo = '$length bytes';
        } else if (length < 1024 * 1024) {
          sizeInfo = '${(length / 1024).toStringAsFixed(1)} KB';
        } else {
          sizeInfo = '${(length / (1024 * 1024)).toStringAsFixed(1)} MB';
        }
        
        return 'Binary data: $sizeInfo';
      } else {
        final str = body.toString();
        if (str.isEmpty || str.startsWith('Instance of')) {
          return 'Non-serializable data: ${body.runtimeType}';
        }
        final length = str.length;
        final preview = length > 100 ? str.substring(0, 100) : str;
        final previewSuffix = length > 100 ? '...' : '';
        
        return '${body.runtimeType} (${length} chars)\n'
            'Preview: $preview$previewSuffix';
      }
    } catch (e) {
      return 'Error generating summary: $e';
    }
  }

  /// Format response body for logging (legacy method for data field)
  dynamic _formatResponseBody(dynamic body) {
    if (body == null) return null;

    if (body is String) {
      return body;
    }

    if (body is Map || body is List) {
      return body;
    }

    return body.toString();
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
