import 'package:dartz/dartz.dart';
import 'app_exceptions.dart';

typedef Result<T> = Either<AppException, T>;

extension ResultExtensions<T> on Result<T> {
  T getOrThrow() {
    return fold(
      (AppException exception) => throw exception,
      (T value) => value,
    );
  }

  T getOrElse(T defaultValue) {
    return fold((AppException exception) => defaultValue, (T value) => value);
  }

  void onSuccess(void Function(T) action) {
    fold((AppException exception) => null, (T value) => action(value));
  }

  void onError(void Function(AppException) action) {
    fold((AppException exception) => action(exception), (T value) => null);
  }
}
