import '../error/failures.dart';

/// A simple Result type that replaces Dartz Either
/// Can be either Success with data or Error with failure
sealed class Result<T> {
  const Result();
}

class Success<T> extends Result<T> {
  final T data;
  const Success(this.data);
}

class Error<T> extends Result<T> {
  final Failure failure;
  const Error(this.failure);
}

/// Extension methods for easier usage
extension ResultExtension<T> on Result<T> {
  /// Check if result is success
  bool get isSuccess => this is Success<T>;
  
  /// Check if result is error
  bool get isError => this is Error<T>;
  
  /// Get data if success, null otherwise
  T? get data => this is Success<T> ? (this as Success<T>).data : null;
  
  /// Get failure if error, null otherwise
  Failure? get failure => this is Error<T> ? (this as Error<T>).failure : null;
  
  /// Execute callback if success
  void onSuccess(void Function(T data) callback) {
    if (this is Success<T>) {
      callback((this as Success<T>).data);
    }
  }
  
  /// Execute callback if error
  void onError(void Function(Failure failure) callback) {
    if (this is Error<T>) {
      callback((this as Error<T>).failure);
    }
  }
  
  /// Transform success data
  Result<R> map<R>(R Function(T data) transform) {
    return switch (this) {
      Success<T> success => Success(transform(success.data)),
      Error<T> error => Error(error.failure),
    };
  }
  
  /// Handle both cases
  R fold<R>(
    R Function(Failure failure) onError,
    R Function(T data) onSuccess,
  ) {
    return switch (this) {
      Success<T> success => onSuccess(success.data),
      Error<T> error => onError(error.failure),
    };
  }
}
