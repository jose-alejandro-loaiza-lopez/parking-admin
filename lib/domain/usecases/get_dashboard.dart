import 'dart:async';

import '../../core/utils/clock.dart';
import '../entities/dashboard_data.dart';
import '../entities/vehicle_type.dart';
import '../repositories/parking_repository.dart';
import '../repositories/vehicle_type_repository.dart';

/// Carga todo lo que necesita la pantalla principal.
///
/// Las tres lecturas se ejecutan en paralelo para reducir el número de
/// "viajes" a la base de datos. El conteo de activos se deriva de la propia
/// lista, así que no requiere una consulta adicional.
class GetDashboard {
  GetDashboard({
    required ParkingRepository parkingRepository,
    required VehicleTypeRepository vehicleTypeRepository,
    Clock clock = systemClock,
  })  : _parkingRepository = parkingRepository,
        _vehicleTypeRepository = vehicleTypeRepository,
        _clock = clock;

  final ParkingRepository _parkingRepository;
  final VehicleTypeRepository _vehicleTypeRepository;
  final Clock _clock;

  Future<DashboardData> call() async {
    final now = _clock();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final (records, types, today) = await (
      _parkingRepository.getActive(),
      _vehicleTypeRepository.getAll(),
      _parkingRepository.getSummary(startOfDay, endOfDay),
    ).wait;

    return DashboardData(
      activeRecords: records,
      vehicleTypesById: _indexById(types),
      today: today,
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
