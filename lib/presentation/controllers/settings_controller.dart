import '../../core/error/app_exception.dart';
import '../../core/result/result.dart';
import '../../domain/repositories/backup_file_repository.dart';
import '../../domain/services/backup_codec.dart';
import '../../domain/usecases/clear_parking_records.dart';
import '../../domain/usecases/export_backup.dart';
import '../../domain/usecases/import_backup.dart';
import 'base_controller.dart';

/// Estado de la pantalla de configuración.
class SettingsController extends BaseController {
  SettingsController({
    required ExportBackup exportBackup,
    required ImportBackup importBackup,
    required ClearParkingRecords clearParkingRecords,
    required BackupFileRepository backupFileRepository,
  })  : _exportBackup = exportBackup,
        _importBackup = importBackup,
        _clearParkingRecords = clearParkingRecords,
        _backupFiles = backupFileRepository;

  final ExportBackup _exportBackup;
  final ImportBackup _importBackup;
  final ClearParkingRecords _clearParkingRecords;
  final BackupFileRepository _backupFiles;

  bool _isBusy = false;

  bool get isBusy => _isBusy;

  Future<Result<String>> exportBackup({
    DateTime? start,
    DateTime? end,
    BackupFormat format = BackupFormat.json,
  }) async {
    if (_isBusy) {
      return const Failure(BackupException('Hay otra operación en curso'));
    }
    _isBusy = true;
    notify();

    final result = await _exportBackup(
      start: start,
      end: end,
      format: format,
    );
    Result<String> response;

    switch (result) {
      case Success(:final value):
        try {
          await _backupFiles.shareBackupFile(
            value,
            'parking_backup_${DateTime.now().millisecondsSinceEpoch}'
            '.${format.extension}',
          );
          response = const Success('Archivo exportado correctamente');
        } catch (_) {
          response = const Failure(
            BackupException('No se pudo compartir el archivo'),
          );
        }
      case Failure(:final error):
        response = Failure(error);
    }

    _isBusy = false;
    notify();
    return response;
  }

  /// Devuelve `null` si el usuario cancela la selección del archivo.
  Future<Result<int>?> importBackup() async {
    if (_isBusy) {
      return const Failure(BackupException('Hay otra operación en curso'));
    }

    _isBusy = true;
    notify();

    try {
      final content = await _backupFiles.pickBackupFile();
      if (content == null) return null;
      return await _importBackup(content);
    } catch (_) {
      return const Failure(
        BackupException('No se pudo leer el archivo seleccionado'),
      );
    } finally {
      _isBusy = false;
      notify();
    }
  }

  Future<Result<void>> clearAllRecords() async {
    final result = await _clearParkingRecords();
    return result;
  }
}
