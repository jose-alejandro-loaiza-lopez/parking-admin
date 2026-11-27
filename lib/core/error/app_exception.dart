/// Errores de negocio que pueden mostrarse directamente al usuario.
sealed class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Datos inválidos enviados desde la interfaz.
final class ValidationException extends AppException {
  const ValidationException(super.message);
}

/// Fallo inesperado de la base de datos local.
final class StorageException extends AppException {
  const StorageException([super.message = 'No se pudieron acceder a los datos']);
}

/// Fallo al exportar o importar un respaldo.
final class BackupException extends AppException {
  const BackupException(super.message);
}
