import '../entities/income_by_type.dart';
import '../entities/parking_record.dart';
import '../entities/period_summary.dart';

/// Contrato de persistencia de registros de parqueo.
abstract interface class ParkingRepository {
  Future<List<ParkingRecord>> getActive();

  Future<List<ParkingRecord>> getAll();

  Future<List<ParkingRecord>> getByDateRange(DateTime start, DateTime end);

  Future<List<ParkingRecord>> getCompletedInRange(DateTime start, DateTime end);

  /// Ingresos y cantidad de vehículos atendidos en un rango, en una sola
  /// consulta.
  Future<PeriodSummary> getSummary(DateTime start, DateTime end);

  Future<List<IncomeByType>> getIncomeByType(DateTime start, DateTime end);

  /// Claves de identidad de todos los registros, para deduplicar importaciones
  /// con una sola lectura.
  Future<Set<String>> getRecordKeys();

  Future<int> add(ParkingRecord record);

  Future<void> update(ParkingRecord record);

  Future<int> delete(int id);

  Future<void> clearAll();

  Future<void> addAll(List<ParkingRecord> records);
}
