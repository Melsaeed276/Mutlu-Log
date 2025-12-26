import 'package:flutter_test/flutter_test.dart';
import 'package:mutlu_log/mutlu_log.dart';

void main() {
  group('LogLevel', () {
    test('should have correct values in order', () {
      expect(LogLevel.debug.value, 0);
      expect(LogLevel.info.value, 1);
      expect(LogLevel.warn.value, 2);
      expect(LogLevel.error.value, 3);
    });

    test('should have correct names', () {
      expect(LogLevel.debug.name, 'debug');
      expect(LogLevel.info.name, 'info');
      expect(LogLevel.warn.name, 'warn');
      expect(LogLevel.error.name, 'error');
    });

    test('should support comparison', () {
      expect(LogLevel.debug.value < LogLevel.info.value, true);
      expect(LogLevel.info.value < LogLevel.warn.value, true);
      expect(LogLevel.warn.value < LogLevel.error.value, true);
      expect(LogLevel.error.value > LogLevel.debug.value, true);
    });

    test('should have all levels accessible', () {
      final levels = LogLevel.values;
      expect(levels.length, 4);
      expect(levels.contains(LogLevel.debug), true);
      expect(levels.contains(LogLevel.info), true);
      expect(levels.contains(LogLevel.warn), true);
      expect(levels.contains(LogLevel.error), true);
    });
  });
}

