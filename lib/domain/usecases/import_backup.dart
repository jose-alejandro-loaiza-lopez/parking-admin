import '../../core/error/app_exception.dart';
import '../../core/result/result.dart';
import '../entities/parking_record.dart';
import '../entities/vehicle_type.dart';
import '../repositories/parking_repository.dart';
import '../repositories/vehicle_type_repository.dart';
import '../services/backup_codec.dart';

/// Restaura un respaldo sin duplicar registros.
///
/// Acepta archivos JSON y CSV; el formato se detecta por el contenido.
/// Optimización clave: en lugar de consultar la base por cada fila, hace una
/// sola lectura del catálogo, una sola lectura de las claves existentes y un
/// solo lote de inserción.
class ImportBackup {
  ImportBackup({
    required ParkingRepository parkingRepository,
    required VehicleTypeRepository vehicleTypeRepository,
    required BackupCodecRegistry backupCodecs,
  })  : _parkingRepository = parkingRepository,
        _vehicleTypeRepository = vehicleTypeRepository,
        _backupCodecs = backupCodecs;

  final ParkingRepository _parkingRepository;
  final VehicleTypeRepository _vehicleTypeRepository;
  final BackupCodecRegistry _backupCodecs;

  Future<Result<int>> call(String content) async {
    try {
      final payload = _backupCodecs.detect(content).decode(content);

      final (existingTypes, existingKeys) = await (
        _vehicleTypeRepository.getAll(),
        _parkingRepository.getRecordKeys(),
      ).wait;

      final typeIdMap = await _restoreTypes(
        payload.types,
        existingTypes,
      );

      final newRecords = <ParkingRecord>[];
      for (final record in payload.records) {
        final mappedTypeId =
            typeIdMap[record.vehicleTypeId] ?? record.vehicleTypeId;
        final candidate = record.copyWith(vehicleTypeId: mappedTypeId);
        if (existingKeys.add(candidate.identityKey)) {
          newRecords.add(candidate);
        }
      }

      if (newRecords.isNotEmpty) {
        await _parkingRepository.addAll(newRecords);
      }

      return Success(newRecords.length);
    } on AppException catch (error) {
      return Failure(error);
    } catch (_) {
      return const Failure(BackupException('No se pudo importar el respaldo'));
    }
  }

  Future<Map<int, int>> _restoreTypes(
    List<VehicleType> importedTypes,
    List<VehicleType> existingTypes,
  ) async {
    final byName = <String, VehicleType>{};
    for (final type in existingTypes) {
      byName[type.name.trim().toLowerCase()] = type;
    }

    final typeIdMap = <int, int>{};
    final newTypes = <VehicleType>[];
    final oldIds = <int>[];

    for (final type in importedTypes) {
      final oldId = type.id;
      if (oldId == null) continue;

      final existing = byName[type.name.trim().toLowerCase()];
      if (existing?.id != null) {
        typeIdMap[oldId] = existing!.id!;
        continue;
      }

      newTypes.add(
        VehicleType(
          name: type.name,
          pricingType: type.pricingType,
          price: type.price,
          isCustom: type.isCustom,
          isDefault: type.isDefault,
        ),
      );
      oldIds.add(oldId);
    }

    if (newTypes.isNotEmpty) {
      final newIds = await _vehicleTypeRepository.addAll(newTypes);
      for (var i = 0; i < newIds.length && i < oldIds.length; i++) {
        typeIdMap[oldIds[i]] = newIds[i];
      }
    }

    return typeIdMap;
  }
}
