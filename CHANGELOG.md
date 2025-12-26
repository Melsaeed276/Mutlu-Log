# Changelog

All notable changes to the mutlu_log package will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2024-12-26

### Added
- Initial release of mutlu_log package
- `AppLog` class for centralized logging
- Support for multiple log levels: debug, info, warn, error
- Tag-based log categorization
- Multiple output formats: pretty (human-readable) and JSON (structured)
- Configuration via dart-define flags or environment variables
- Tag filtering support
- `DioLogInterceptor` for comprehensive HTTP request/response logging
- Request logging: method, URL, headers (sanitized), body, query parameters
- Response logging: status code, headers, body, duration in milliseconds
- Error logging: error type, status code, error body, stack traces
- Automatic header sanitization for sensitive data (Authorization, API keys, etc.)
- Body truncation for long responses
- Comprehensive unit and integration tests
- Full API documentation

### Features
- Flexible configuration through multiple sources (dart-define, environment, explicit params)
- Debug-only logging by default (respects `kDebugMode`)
- JSON format support for log aggregation and analysis
- Level-based filtering to reduce noise
- Tag-based filtering for focused debugging
- IDE-friendly logging via `dart:developer.log`
- Graceful error handling and fallbacks

### Documentation
- Complete README with usage examples
- API documentation for all public classes and methods
- Configuration guide for dart-define and dotenv
- Best practices and usage patterns
- Integration examples for Dio HTTP client

