/// Acceso a archivos de respaldo (seleccionar y compartir).
///
/// Se abstrae para que los casos de uso y la interfaz no dependan de plugins
/// del sistema operativo y puedan probarse con dobles.
abstract interface class BackupFileRepository {
  /// Devuelve el contenido del archivo elegido o `null` si el usuario cancela.
  ///
  /// Acepta respaldos JSON y CSV; el formato se detecta por el contenido.
  Future<String?> pickBackupFile();

  Future<void> shareBackupFile(String content, String fileName);
}
