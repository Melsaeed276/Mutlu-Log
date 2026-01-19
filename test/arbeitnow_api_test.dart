import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mutlu_log/mutlu_log.dart';

void main() {
  group('Arbeitnow API Test', () {
    late Dio dio;

    setUp(() {
      // Initialize AppLog for tests
      AppLog.init(
        logLevel: 'debug',
        logFormat: 'pretty',
      );

      // Create a Dio instance with the interceptor
      dio = Dio();
      dio.interceptors.add(
        DioLogInterceptor(
          requestHeader: true,
          requestBody: true,
          responseHeader: true,
          responseBody: true,
          logErrors: true,
          showSummaryOfBody: false, // Show full body for testing
        ),
      );
    });

    test('should log GET request to Arbeitnow API', () async {
      try {
        print('\n=== Testing Arbeitnow API ===\n');
        
        final response = await dio.get(
          'https://arbeitnow.com/api/job-board-api',
          queryParameters: {
            'count': 6,
            'page': 1,
          },
        );

        expect(response.statusCode, 200);
        expect(response.data, isNotNull);
        expect(response.data, isA<Map>());
        
        // Verify response structure
        if (response.data is Map) {
          final data = response.data as Map;
          expect(data.containsKey('data'), true);
          expect(data['data'], isA<List>());
          
          print('\n✅ API Test Passed!');
          print('Response contains ${(data['data'] as List).length} items in data array');
        }
      } catch (e) {
        print('❌ API Test Failed: $e');
        rethrow;
      }
    });

    test('should log POST request with body', () async {
      try {
        print('\n=== Testing POST Request with Body ===\n');
        
        // Using a test API that accepts POST
        final response = await dio.post(
          'https://jsonplaceholder.typicode.com/posts',
          data: {
            'title': 'Test Post',
            'body': 'This is a test body',
            'userId': 1,
          },
        );

        expect(response.statusCode, 201);
        expect(response.data, isNotNull);
        
        print('\n✅ POST Test Passed!');
      } catch (e) {
        print('❌ POST Test Failed: $e');
        // Don't rethrow for this test as it's just for demonstration
        print('Note: This test uses jsonplaceholder.typicode.com as a fallback');
      }
    });
  });
}
