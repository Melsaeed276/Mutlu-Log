# mutlu_log Examples

This directory contains examples of how to use the mutlu_log package in different scenarios.

## Basic Usage

```dart
import 'package:mutlu_log/mutlu_log.dart';

void main() {
  // Initialize logging
  AppLog.init();
  
  // Log at different levels
  AppLog.d('This is a debug message', tag: 'Example');
  AppLog.i('This is an info message', tag: 'Example');
  AppLog.w('This is a warning message', tag: 'Example');
  AppLog.e('This is an error message', tag: 'Example');
}
```

## With Additional Data

```dart
import 'package:mutlu_log/mutlu_log.dart';

void main() {
  AppLog.init();
  
  // Log with structured data
  AppLog.i(
    'User logged in',
    tag: 'Auth',
    data: {
      'user_id': 123,
      'username': 'john_doe',
      'timestamp': DateTime.now().toIso8601String(),
    },
  );
  
  // Log with error and stack trace
  try {
    throw Exception('Something went wrong');
  } catch (e, stackTrace) {
    AppLog.e(
      'Operation failed',
      tag: 'Business Logic',
      error: e,
      stackTrace: stackTrace,
      data: {
        'operation': 'data_processing',
        'input_size': 1000,
      },
    );
  }
}
```

## Configuration Examples

### Using dart-define

```bash
# Debug level with pretty format
flutter run --dart-define=LOG_LEVEL=debug --dart-define=LOG_FORMAT=pretty

# Info level with JSON format
flutter run --dart-define=LOG_LEVEL=info --dart-define=LOG_FORMAT=json

# Filter to specific tags only
flutter run --dart-define=LOG_TAGS=Network,Database,Auth

# Combined configuration
flutter run \
  --dart-define=LOG_LEVEL=warn \
  --dart-define=LOG_FORMAT=json \
  --dart-define=LOG_TAGS=Network
```

### Using dotenv

Create a `.env` file:

```env
LOG_LEVEL=debug
LOG_FORMAT=pretty
LOG_TAGS=Network,Auth,Database
```

Then in your app:

```dart
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:mutlu_log/mutlu_log.dart';

Future<void> main() async {
  await dotenv.load(fileName: '.env');
  AppLog.init(dotenvMap: dotenv.env);
  
  runApp(MyApp());
}
```

### Programmatic Configuration

```dart
import 'package:mutlu_log/mutlu_log.dart';

void main() {
  AppLog.init(
    logLevel: 'info',
    logFormat: 'json',
    logTags: 'Network,Auth',
  );
  
  runApp(MyApp());
}
```

## Dio Integration Example

```dart
import 'package:dio/dio.dart';
import 'package:mutlu_log/mutlu_log.dart';

class ApiClient {
  late final Dio _dio;
  
  ApiClient() {
    _dio = Dio(
      BaseOptions(
        baseUrl: 'https://api.example.com',
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
      ),
    );
    
    // Add logging interceptor
    _dio.interceptors.add(
      DioLogInterceptor(
        requestHeader: true,      // Log request headers
        requestBody: true,         // Log request body
        responseHeader: true,      // Log response headers
        responseBody: true,        // Log response body
        logErrors: true,           // Log errors
        maxBodyLength: 1000,       // Truncate long bodies
      ),
    );
  }
  
  Future<Map<String, dynamic>> getUser(int userId) async {
    final response = await _dio.get('/users/$userId');
    return response.data;
  }
  
  Future<Map<String, dynamic>> createPost(Map<String, dynamic> data) async {
    final response = await _dio.post('/posts', data: data);
    return response.data;
  }
}
```

## Tag-Based Filtering Example

```dart
import 'package:mutlu_log/mutlu_log.dart';

void main() {
  // Only show Network and Database logs
  AppLog.init(logTags: 'Network,Database');
  
  // These will be shown
  AppLog.d('Making API request', tag: 'Network');
  AppLog.d('Executing query', tag: 'Database');
  
  // This will be hidden
  AppLog.d('Button tapped', tag: 'UI');
}
```

## JSON Format for Log Analysis

```dart
import 'package:mutlu_log/mutlu_log.dart';

void main() {
  // Enable JSON format for machine-readable logs
  AppLog.init(logFormat: 'json');
  
  AppLog.i(
    'Processing started',
    tag: 'Batch',
    data: {
      'batch_id': 'batch-123',
      'items_count': 1000,
      'priority': 'high',
    },
  );
  
  // Output:
  // {"ts":"2024-12-26T14:23:45.123Z","level":"info","msg":"Processing started","tag":"Batch","data":{"batch_id":"batch-123","items_count":1000,"priority":"high"}}
}
```

## Production Logging Example

```bash
# Run in release mode with JSON logging
flutter run --release \
  --dart-define=LOG_LEVEL=warn \
  --dart-define=LOG_FORMAT=json \
  | tee production.log

# Analyze logs with jq
cat production.log | jq 'select(.level == "error")'
cat production.log | jq 'select(.tag == "Network")'
cat production.log | jq 'select(.data.status >= 500)'
```

## Custom Logging Wrapper Example

```dart
import 'package:mutlu_log/mutlu_log.dart';

class MyAppLogger {
  static const String _tag = 'MyApp';
  
  static void logNavigation(String routeName) {
    AppLog.d(
      'Navigated to $routeName',
      tag: _tag,
      data: {'route': routeName, 'time': DateTime.now().toIso8601String()},
    );
  }
  
  static void logUserAction(String action, [Map<String, dynamic>? data]) {
    AppLog.i(
      'User action: $action',
      tag: _tag,
      data: {
        'action': action,
        ...?data,
      },
    );
  }
  
  static void logError(String message, Object error, [StackTrace? stack]) {
    AppLog.e(
      message,
      tag: _tag,
      error: error,
      stackTrace: stack,
    );
  }
}

// Usage
void main() {
  AppLog.init();
  
  MyAppLogger.logNavigation('/home');
  MyAppLogger.logUserAction('button_click', {'button': 'submit'});
  
  try {
    // Some operation
  } catch (e, stack) {
    MyAppLogger.logError('Operation failed', e, stack);
  }
}
```

## Performance Monitoring Example

```dart
import 'package:mutlu_log/mutlu_log.dart';

class PerformanceMonitor {
  static void logOperation(String operation, Duration duration) {
    final level = duration.inMilliseconds > 1000
        ? LogLevel.warn
        : duration.inMilliseconds > 500
            ? LogLevel.info
            : LogLevel.debug;
    
    final message = level == LogLevel.warn
        ? 'Slow operation: $operation'
        : 'Operation completed: $operation';
    
    switch (level) {
      case LogLevel.warn:
        AppLog.w(
          message,
          tag: 'Performance',
          data: {
            'operation': operation,
            'duration_ms': duration.inMilliseconds,
          },
        );
        break;
      case LogLevel.info:
        AppLog.i(
          message,
          tag: 'Performance',
          data: {
            'operation': operation,
            'duration_ms': duration.inMilliseconds,
          },
        );
        break;
      default:
        AppLog.d(
          message,
          tag: 'Performance',
          data: {
            'operation': operation,
            'duration_ms': duration.inMilliseconds,
          },
        );
    }
  }
}

// Usage
Future<void> fetchData() async {
  final stopwatch = Stopwatch()..start();
  
  try {
    // Fetch data
    await Future.delayed(Duration(milliseconds: 800));
  } finally {
    stopwatch.stop();
    PerformanceMonitor.logOperation('fetchData', stopwatch.elapsed);
  }
}
```

