import '../../core/error/app_exception.dart';
import '../../core/result/result.dart';
import '../repositories/parking_repository.dart';
import '../repositories/vehicle_type_repository.dart';
import '../services/backup_codec.dart';

/// Genera el contenido de un respaldo en el formato indicado.
///
/// Si se indica un rango, exporta los registros completados en ese rango; si
/// no, exporta todo el historial.
class ExportBackup {
  ExportBackup({
    required ParkingRepository parkingRepository,
    required VehicleTypeRepository vehicleTypeRepository,
    required BackupCodecRegistry backupCodecs,
  })  : _parkingRepository = parkingRepository,
        _vehicleTypeRepository = vehicleTypeRepository,
        _backupCodecs = backupCodecs;

  final ParkingRepository _parkingRepository;
  final VehicleTypeRepository _vehicleTypeRepository;
  final BackupCodecRegistry _backupCodecs;

  Future<Result<String>> call({
    DateTime? start,
    DateTime? end,
    BackupFormat format = BackupFormat.json,
  }) async {
    try {
      final recordsFuture = start != null && end != null
          ? _parkingRepository.getCompletedInRange(start, end)
          : _parkingRepository.getAll();

      final (records, types) = await (
        recordsFuture,
        _vehicleTypeRepository.getAll(),
      ).wait;

      return Success(
        _backupCodecs
            .forFormat(format)
            .encode(records: records, types: types),
      );
    } on AppException catch (error) {
      return Failure(error);
    } catch (_) {
      return const Failure(BackupException('No se pudo exportar el respaldo'));
    }
  }
}
