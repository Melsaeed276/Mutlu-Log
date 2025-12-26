/// Log levels in order of severity
enum LogLevel {
  /// Debug level - most verbose, for detailed debugging information
  debug(0),
  
  /// Info level - general informational messages
  info(1),
  
  /// Warning level - indicates potential issues
  warn(2),
  
  /// Error level - indicates errors and exceptions
  error(3);

  const LogLevel(this.value);
  
  /// Numeric value for level comparison
  final int value;
}

