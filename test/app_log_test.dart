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
  });
}

