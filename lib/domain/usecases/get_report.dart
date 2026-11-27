import 'dart:async';

import '../entities/report_data.dart';
import '../repositories/parking_repository.dart';

/// Carga los totales y el desglose por tipo de vehículo de un rango.
///
/// Ambas consultas van en paralelo y los totales se obtienen con una sola
/// consulta agregada.
class GetReport {
  GetReport({required ParkingRepository parkingRepository})
      : _parkingRepository = parkingRepository;

  final ParkingRepository _parkingRepository;

  Future<ReportData> call({
    required DateTime start,
    required DateTime end,
  }) async {
    final (summary, incomeByType) = await (
      _parkingRepository.getSummary(start, end),
      _parkingRepository.getIncomeByType(start, end),
    ).wait;

    return ReportData(summary: summary, incomeByType: incomeByType);
  }
}
