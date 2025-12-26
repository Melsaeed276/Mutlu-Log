/// A comprehensive Flutter logging utility with structured output, levels, tags,
/// and multiple formats (pretty/JSON).
///
/// Provides structured logging with:
/// - Log levels (debug, info, warn, error)
/// - Tag-based categorization
/// - Multiple output formats (pretty/JSON)
/// - Configuration via dart-define or environment variables
/// - Filtering by level and tags
library mutlu_log;

export 'src/app_log.dart';
export 'src/log_level.dart';
export 'src/log_format.dart';
export 'src/dio_log_interceptor.dart';

