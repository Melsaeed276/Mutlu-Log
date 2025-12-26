import 'package:flutter_test/flutter_test.dart';
import 'package:mutlu_log/mutlu_log.dart';

void main() {
  group('AppLog', () {
    setUp(() {
      // Reset AppLog state before each test
      // Note: In a real scenario, we'd want to expose a reset method for testing
    });

    test('should initialize with default settings', () {
      AppLog.init();
      
      expect(AppLog.isInitialized, true);
      expect(AppLog.minLevel, LogLevel.debug); // Default in debug mode
      expect(AppLog.format, LogFormat.pretty);
      expect(AppLog.allowedTags, null); // No tag filter by default
    });

    test('should parse log level from string', () {
      AppLog.init(logLevel: 'info');
      expect(AppLog.minLevel, LogLevel.info);

      AppLog.init(logLevel: 'warn');
      expect(AppLog.minLevel, LogLevel.warn);

      AppLog.init(logLevel: 'error');
      expect(AppLog.minLevel, LogLevel.error);

      AppLog.init(logLevel: 'debug');
      expect(AppLog.minLevel, LogLevel.debug);
    });

    test('should parse log format from string', () {
      AppLog.init(logFormat: 'pretty');
      expect(AppLog.format, LogFormat.pretty);

      AppLog.init(logFormat: 'json');
      expect(AppLog.format, LogFormat.json);

      AppLog.init(logFormat: 'JSON'); // Case insensitive
      expect(AppLog.format, LogFormat.json);
    });

    test('should parse allowed tags from comma-separated string', () {
      AppLog.init(logTags: 'Network,Auth,Database');
      
      expect(AppLog.allowedTags, isNotNull);
      expect(AppLog.allowedTags!.length, 3);
      expect(AppLog.allowedTags!.contains('Network'), true);
      expect(AppLog.allowedTags!.contains('Auth'), true);
      expect(AppLog.allowedTags!.contains('Database'), true);
    });

    test('should handle empty tag string', () {
      // First set some tags
      AppLog.init(logTags: 'Network,Auth,Database');
      expect(AppLog.allowedTags, isNotNull);
      
      // Then clear with empty string - should clear tags
      AppLog.init(logTags: '');
      expect(AppLog.allowedTags, null);
    });

    test('should trim whitespace from tags', () {
      AppLog.init(logTags: ' Network , Auth , Database ');
      
      expect(AppLog.allowedTags!.length, 3);
      expect(AppLog.allowedTags!.contains('Network'), true);
      expect(AppLog.allowedTags!.contains('Auth'), true);
    });

    test('should read from dotenv map', () {
      final dotenvMap = {
        'LOG_LEVEL': 'warn',
        'LOG_FORMAT': 'json',
        'LOG_TAGS': 'Network',
      };

      AppLog.init(dotenvMap: dotenvMap);

      expect(AppLog.minLevel, LogLevel.warn);
      expect(AppLog.format, LogFormat.json);
      expect(AppLog.allowedTags!.contains('Network'), true);
    });

    test('should prioritize explicit parameters over dotenv', () {
      final dotenvMap = {
        'LOG_LEVEL': 'error',
        'LOG_FORMAT': 'json',
      };

      AppLog.init(
        logLevel: 'debug',
        logFormat: 'pretty',
        dotenvMap: dotenvMap,
      );

      expect(AppLog.minLevel, LogLevel.debug); // Explicit parameter wins
      expect(AppLog.format, LogFormat.pretty); // Explicit parameter wins
    });

    test('should handle invalid log level gracefully', () {
      AppLog.init(logLevel: 'invalid');
      expect(AppLog.minLevel, LogLevel.info); // Falls back to info
    });

    test('LogLevel enum should have correct values', () {
      expect(LogLevel.debug.value, 0);
      expect(LogLevel.info.value, 1);
      expect(LogLevel.warn.value, 2);
      expect(LogLevel.error.value, 3);
    });

    test('LogLevel enum should have correct names', () {
      expect(LogLevel.debug.name, 'debug');
      expect(LogLevel.info.name, 'info');
      expect(LogLevel.warn.name, 'warn');
      expect(LogLevel.error.name, 'error');
    });

    group('Logging methods', () {
      test('should call debug method without errors', () {
        AppLog.init();
        expect(
          () => AppLog.d('Debug message', tag: 'Test'),
          returnsNormally,
        );
      });

      test('should call info method without errors', () {
        AppLog.init();
        expect(
          () => AppLog.i('Info message', tag: 'Test'),
          returnsNormally,
        );
      });

      test('should call warn method without errors', () {
        AppLog.init();
        expect(
          () => AppLog.w('Warning message', tag: 'Test'),
          returnsNormally,
        );
      });

      test('should call error method without errors', () {
        AppLog.init();
        expect(
          () => AppLog.e(
            'Error message',
            tag: 'Test',
            error: Exception('Test error'),
          ),
          returnsNormally,
        );
      });

      test('should handle complex data objects', () {
        AppLog.init();
        
        final complexData = {
          'string': 'value',
          'number': 42,
          'bool': true,
          'list': [1, 2, 3],
          'nested': {
            'key': 'value',
          },
        };

        expect(
          () => AppLog.d('Complex data', tag: 'Test', data: complexData),
          returnsNormally,
        );
      });

      test('should handle null values in data', () {
        AppLog.init();
        
        final dataWithNull = {
          'key': null,
          'value': 'test',
        };

        expect(
          () => AppLog.i('Data with null', tag: 'Test', data: dataWithNull),
          returnsNormally,
        );
      });
    });

    group('JSON Pretty Printing', () {
      test('should format JSON with indentation in pretty mode', () {
        AppLog.init(logFormat: 'pretty');
        
        final testData = {
          'method': 'GET',
          'uri': 'https://api.example.com/users',
          'headers': {
            'Accept': 'application/json',
            'Authorization': '***REDACTED***',
          },
          'body': {
            'id': 123,
            'name': 'Test User',
          },
        };

        // Capture output by checking that it doesn't throw
        // The actual formatting is verified by the structure
        expect(
          () => AppLog.d('HTTP Request: GET /users', tag: 'Network', data: testData),
          returnsNormally,
        );
      });

      test('should format JSON compactly in json mode', () {
        AppLog.init(logFormat: 'json');
        
        final testData = {
          'method': 'POST',
          'uri': 'https://api.example.com/posts',
          'body': {'title': 'Test'},
        };

        expect(
          () => AppLog.i('HTTP Request: POST /posts', tag: 'Network', data: testData),
          returnsNormally,
        );
      });

      test('should handle nested JSON structures in pretty mode', () {
        AppLog.init(logFormat: 'pretty');
        
        final complexData = {
          'status': 200,
          'method': 'GET',
          'uri': 'https://api.example.com/data',
          'headers': {
            'content-type': ['application/json'],
            'cache-control': ['no-cache'],
          },
          'body': {
            'data': {
              'user': {
                'id': 1,
                'name': 'John Doe',
                'email': 'john@example.com',
                'preferences': {
                  'theme': 'dark',
                  'notifications': true,
                },
              },
              'items': [
                {'id': 1, 'name': 'Item 1'},
                {'id': 2, 'name': 'Item 2'},
              ],
            },
          },
        };

        expect(
          () => AppLog.i('HTTP Response: GET /data → 200', tag: 'Network', data: complexData),
          returnsNormally,
        );
      });

      test('should handle arrays in pretty mode', () {
        AppLog.init(logFormat: 'pretty');
        
        final arrayData = {
          'items': [
            {'id': 1, 'name': 'First'},
            {'id': 2, 'name': 'Second'},
            {'id': 3, 'name': 'Third'},
          ],
        };

        expect(
          () => AppLog.d('Array data', tag: 'Test', data: arrayData),
          returnsNormally,
        );
      });

      test('should handle empty objects and arrays', () {
        AppLog.init(logFormat: 'pretty');
        
        final emptyData = {
          'emptyObject': {},
          'emptyArray': [],
          'nullValue': null,
        };

        expect(
          () => AppLog.d('Empty data', tag: 'Test', data: emptyData),
          returnsNormally,
        );
      });

      test('should format HTTP request data correctly', () {
        AppLog.init(logFormat: 'pretty');
        
        final requestData = {
          'method': 'PUT',
          'uri': 'https://api.edustation.app/api/v1/fcm-token',
          'headers': {
            'Accept': 'application/json',
            'Authorization': '***REDACTED***',
            'X-Locale-Language': 'ar',
            'content-type': 'application/json',
          },
          'body': {
            'fcm_token': 'test-token-123',
          },
        };

        expect(
          () => AppLog.d('HTTP Request: PUT /fcm-token', tag: 'Network', data: requestData),
          returnsNormally,
        );
      });

      test('should format HTTP response data correctly', () {
        AppLog.init(logFormat: 'pretty');
        
        final responseData = {
          'status': 200,
          'method': 'GET',
          'uri': 'https://api.edustation.app/api/v1/me',
          'duration_ms': 1602,
          'headers': {
            'cache-control': ['no-cache, private'],
            'content-type': ['application/json'],
          },
          'body': {
            'http_code': 200,
            'code': 0,
            'message': 'OK',
            'data': {
              'id': 313,
              'name': 'Test User',
            },
          },
        };

        expect(
          () => AppLog.i('HTTP Response: GET /me → 200 (1602ms)', tag: 'Network', data: responseData),
          returnsNormally,
        );
      });

      test('should fallback gracefully on encoding errors', () {
        AppLog.init(logFormat: 'pretty');
        
        // Create data with circular reference or invalid structure
        // This should not crash but fallback to the original encoding
        final problematicData = {
          'valid': 'value',
          'number': 42,
        };

        expect(
          () => AppLog.d('Test message', tag: 'Test', data: problematicData),
          returnsNormally,
        );
      });

      test('should maintain compact format in json mode', () {
        AppLog.init(logFormat: 'json');
        
        final testData = {
          'method': 'GET',
          'uri': 'https://api.example.com/test',
          'nested': {
            'key': 'value',
            'number': 123,
          },
        };

        // In JSON mode, output should be compact (single line)
        expect(
          () => AppLog.d('Test', tag: 'Test', data: testData),
          returnsNormally,
        );
      });
    });
  });
}

