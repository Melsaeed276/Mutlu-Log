import 'package:flutter_test/flutter_test.dart';
import 'package:mutlu_log/mutlu_log.dart';

void main() {
  group('LogFormat', () {
    test('should have pretty format', () {
      expect(LogFormat.pretty.name, 'pretty');
    });

    test('should have json format', () {
      expect(LogFormat.json.name, 'json');
    });

    test('should have all formats accessible', () {
      final formats = LogFormat.values;
      expect(formats.length, 2);
      expect(formats.contains(LogFormat.pretty), true);
      expect(formats.contains(LogFormat.json), true);
    });
  });
}

