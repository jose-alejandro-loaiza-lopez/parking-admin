import 'dart:async';

import '../entities/history_data.dart';
import '../entities/vehicle_type.dart';
import '../repositories/parking_repository.dart';
import '../repositories/vehicle_type_repository.dart';

/// Carga los registros de un rango junto con el catálogo de tipos.
///
/// El catálogo se pide en paralelo con los registros y normalmente se resuelve
/// desde la caché en memoria.
class GetHistory {
  GetHistory({
    required ParkingRepository parkingRepository,
    required VehicleTypeRepository vehicleTypeRepository,
  })  : _parkingRepository = parkingRepository,
        _vehicleTypeRepository = vehicleTypeRepository;

  final ParkingRepository _parkingRepository;
  final VehicleTypeRepository _vehicleTypeRepository;

  Future<HistoryData> call({
    required DateTime start,
    required DateTime end,
  }) async {
    final (records, types) = await (
      _parkingRepository.getByDateRange(start, end),
      _vehicleTypeRepository.getAll(),
    ).wait;

    return HistoryData(
      records: records,
      vehicleTypesById: _indexById(types),
    );
  }

  Map<int, VehicleType> _indexById(List<VehicleType> types) {
    final result = <int, VehicleType>{};
    for (final type in types) {
      final id = type.id;
      if (id != null) result[id] = type;
    }
    return result;
  }
}
