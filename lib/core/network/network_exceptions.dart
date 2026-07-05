/// Thrown by [ApiClient] when an HTTP call fails, times out, or the
/// remote API returns a non-2xx status. Carries enough context for
/// the calling repository to build a user-friendly message.
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  @override
  String toString() => 'ApiException($statusCode): $message';
}

class NoInternetException extends ApiException {
  const NoInternetException() : super('No internet connection. Please check your network.');
}

class TimeoutExceptionCustom extends ApiException {
  const TimeoutExceptionCustom() : super('The request timed out. Please try again.');
}
