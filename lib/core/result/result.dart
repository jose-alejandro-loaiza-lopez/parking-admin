import '../error/app_exception.dart';

/// Resultado explícito de una operación de negocio.
///
/// Evita usar excepciones para flujos esperados (validaciones, archivos
/// inválidos, etc.) y obliga a la capa de presentación a manejar ambos casos.
sealed class Result<T> {
  const Result();

  bool get isSuccess => this is Success<T>;

  bool get isFailure => this is Failure<T>;

  T? get valueOrNull => switch (this) {
        Success<T>(:final value) => value,
        Failure<T>() => null,
      };

  AppException? get errorOrNull => switch (this) {
        Failure<T>(:final error) => error,
        Success<T>() => null,
      };
}

final class Success<T> extends Result<T> {
  const Success(this.value);

  final T value;
}

final class Failure<T> extends Result<T> {
  const Failure(this.error);

  final AppException error;
}
