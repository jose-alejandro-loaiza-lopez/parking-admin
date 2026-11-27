import 'package:parking_admin/domain/entities/income_by_type.dart';
import 'package:parking_admin/domain/entities/parking_record.dart';
import 'package:parking_admin/domain/entities/period_summary.dart';
import 'package:parking_admin/domain/repositories/parking_repository.dart';

/// Doble en memoria del repositorio de parqueo.
///
/// Incluye contadores para verificar cuántas lecturas hace cada caso de uso.
class FakeParkingRepository implements ParkingRepository {
  FakeParkingRepository({
    List<ParkingRecord> records = const [],
    List<IncomeByType> incomeByType = const [],
    this.summaryOverride,
    this.failReads = false,
  })  : records = List<ParkingRecord>.of(records),
        incomeByType = List<IncomeByType>.of(incomeByType);

  final List<ParkingRecord> records;
  final List<IncomeByType> incomeByType;
  final PeriodSummary? summaryOverride;
  final bool failReads;

  int getActiveCalls = 0;
  int getAllCalls = 0;
  int getByDateRangeCalls = 0;
  int getCompletedInRangeCalls = 0;
  int getSummaryCalls = 0;
  int getIncomeByTypeCalls = 0;
  int getRecordKeysCalls = 0;
  int addCalls = 0;
  int updateCalls = 0;
  int deleteCalls = 0;
  int clearAllCalls = 0;
  int addAllCalls = 0;

  int _nextId = 100;

  @override
  Future<List<ParkingRecord>> getActive() async {
    getActiveCalls++;
    if (failReads) throw StateError('fallo simulado');
    return records.where((record) => record.isActive).toList();
  }

  @override
  Future<List<ParkingRecord>> getAll() async {
    getAllCalls++;
    return List<ParkingRecord>.of(records);
  }

  @override
  Future<List<ParkingRecord>> getByDateRange(
    DateTime start,
    DateTime end,
  ) async {
    getByDateRangeCalls++;
    return records
        .where(
          (record) =>
              !record.checkIn.isBefore(start) && !record.checkIn.isAfter(end),
        )
        .toList();
  }

  @override
  Future<List<ParkingRecord>> getCompletedInRange(
    DateTime start,
    DateTime end,
  ) async {
    getCompletedInRangeCalls++;
    return records
        .where(
          (record) =>
              !record.isActive &&
              record.checkOut != null &&
              !record.checkOut!.isBefore(start) &&
              !record.checkOut!.isAfter(end),
        )
        .toList();
  }

  @override
  Future<PeriodSummary> getSummary(DateTime start, DateTime end) async {
    getSummaryCalls++;
    final override = summaryOverride;
    if (override != null) return override;

    final completed = await getCompletedInRange(start, end);
    return PeriodSummary(
      totalIncome: completed.fold(
        0,
        (sum, record) => sum + (record.totalAmount ?? 0),
      ),
      completedCount: completed.length,
    );
  }

  @override
  Future<List<IncomeByType>> getIncomeByType(
    DateTime start,
    DateTime end,
  ) async {
    getIncomeByTypeCalls++;
    return incomeByType;
  }

  @override
  Future<Set<String>> getRecordKeys() async {
    getRecordKeysCalls++;
    return records.map((record) => record.identityKey).toSet();
  }

  @override
  Future<int> add(ParkingRecord record) async {
    addCalls++;
    final id = record.id ?? _nextId++;
    records.add(record.copyWith(id: id));
    return id;
  }

  @override
  Future<void> update(ParkingRecord record) async {
    updateCalls++;
    final index = records.indexWhere((item) => item.id == record.id);
    if (index >= 0) records[index] = record;
  }

  @override
  Future<int> delete(int id) async {
    deleteCalls++;
    records.removeWhere((record) => record.id == id);
    return 1;
  }

  @override
  Future<void> clearAll() async {
    clearAllCalls++;
    records.clear();
  }

  @override
  Future<void> addAll(List<ParkingRecord> newRecords) async {
    addAllCalls++;
    for (final record in newRecords) {
      final id = record.id ?? _nextId++;
      records.add(record.copyWith(id: id));
    }
  }
}
