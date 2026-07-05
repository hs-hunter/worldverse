/// A lightweight Result type used instead of throwing raw exceptions
/// through the UI layer. Every repository/service method returns a
/// [Result] so screens can render loading/error/data states cleanly
/// without try/catch scattered across widgets.
sealed class Result<T> {
  const Result();

  factory Result.success(T data) = Success<T>;
  factory Result.failure(String message, {Object? cause}) = Failure<T>;

  R when<R>({
    required R Function(T data) success,
    required R Function(String message) failure,
  }) {
    final self = this;
    if (self is Success<T>) return success(self.data);
    if (self is Failure<T>) return failure(self.message);
    throw StateError('Unhandled Result subtype');
  }

  bool get isSuccess => this is Success<T>;
}

class Success<T> extends Result<T> {
  final T data;
  const Success(this.data);
}

class Failure<T> extends Result<T> {
  final String message;
  final Object? cause;
  const Failure(this.message, {this.cause});
}
