/// Exception thrown when server-related errors occur.
///
/// This exception is typically thrown by data sources when they encounter
/// server-side errors, such as internal server errors, service unavailability,
/// or API endpoint failures.
class ServerException implements Exception {
  /// The descriptive message explaining the server error.
  final String message;

  /// Creates a [ServerException] with the given error [message].
  const ServerException({required this.message});
}

/// Exception thrown when cache-related operations fail.
///
/// This exception is typically thrown by local data sources when they encounter
/// issues with caching operations, such as cache corruption, storage failures,
/// or cache access problems.
class CacheException implements Exception {
  /// The descriptive message explaining the cache error.
  final String message;

  /// Creates a [CacheException] with the given error [message].
  const CacheException({required this.message});
}

/// Exception thrown when network connectivity issues occur.
///
/// This exception is typically thrown when network requests fail due to
/// connectivity problems, timeout issues, or network infrastructure failures.
/// It represents technical network-level errors rather than HTTP response errors.
class NetworkException implements Exception {
  /// The descriptive message explaining the network error.
  final String message;

  /// Creates a [NetworkException] with the given error [message].
  const NetworkException({required this.message});
}

/// Exception thrown when data validation fails.
///
/// This exception is typically thrown when input data doesn't meet the required
/// validation criteria, such as invalid email formats, missing required fields,
/// or data that doesn't conform to business rules.
class ValidationException implements Exception {
  /// The descriptive message explaining the validation error.
  final String message;

  /// Creates a [ValidationException] with the given error [message].
  const ValidationException({required this.message});
}
