import '../../domain/entities/income_by_type.dart';
import '../../domain/entities/parking_record.dart';
import '../../domain/entities/period_summary.dart';
import '../../domain/repositories/parking_repository.dart';
import '../local/parking_record_dao.dart';
import '../mappers/entity_mappers.dart';

/// Implementación SQLite del repositorio de parqueo.
class ParkingRepositoryImpl implements ParkingRepository {
  ParkingRepositoryImpl(this._dao);

  final ParkingRecordDao _dao;

  @override
  Future<List<ParkingRecord>> getActive() async {
    final rows = await _dao.getActive();
    return rows.map(ParkingRecordMapper.fromMap).toList();
  }

  @override
  Future<List<ParkingRecord>> getAll() async {
    final rows = await _dao.getAll();
    return rows.map(ParkingRecordMapper.fromMap).toList();
  }

  @override
  Future<List<ParkingRecord>> getByDateRange(
    DateTime start,
    DateTime end,
  ) async {
    final rows = await _dao.getByDateRange(start, end);
    return rows.map(ParkingRecordMapper.fromMap).toList();
  }

  @override
  Future<List<ParkingRecord>> getCompletedInRange(
    DateTime start,
    DateTime end,
  ) async {
    final rows = await _dao.getCompletedInRange(start, end);
    return rows.map(ParkingRecordMapper.fromMap).toList();
  }

  @override
  Future<PeriodSummary> getSummary(DateTime start, DateTime end) async {
    final row = await _dao.getSummary(start, end);
    return PeriodSummary(
      totalIncome: (row['total'] as num? ?? 0).toDouble(),
      completedCount: (row['count'] as num? ?? 0).toInt(),
    );
  }

  @override
  Future<List<IncomeByType>> getIncomeByType(
    DateTime start,
    DateTime end,
  ) async {
    final rows = await _dao.getIncomeByType(start, end);
    return rows
        .map(
          (row) => IncomeByType(
            typeName: row['name'] as String,
            count: (row['count'] as num).toInt(),
            total: (row['total'] as num).toDouble(),
          ),
        )
        .toList();
  }

  @override
  Future<Set<String>> getRecordKeys() async {
    final rows = await _dao.getIdentityColumns();
    final keys = <String>{};
    for (final row in rows) {
      final checkIn = DateTime.tryParse(row['check_in'] as String? ?? '');
      if (checkIn == null) continue;
      final checkOutRaw = row['check_out'] as String?;
      keys.add(
        ParkingRecord.identityKeyOf(
          plate: row['plate'] as String?,
          checkIn: checkIn,
          checkOut:
              checkOutRaw == null ? null : DateTime.tryParse(checkOutRaw),
        ),
      );
    }
    return keys;
  }

  @override
  Future<int> add(ParkingRecord record) {
    return _dao.insert(ParkingRecordMapper.toMap(record));
  }

  @override
  Future<void> update(ParkingRecord record) async {
    final id = record.id;
    if (id == null) {
      throw ArgumentError('El registro debe tener id para actualizarse');
    }
    await _dao.update(ParkingRecordMapper.toMap(record), id);
  }

  @override
  Future<int> delete(int id) => _dao.delete(id);

  @override
  Future<void> clearAll() => _dao.clearAll();

  @override
  Future<void> addAll(List<ParkingRecord> records) {
    return _dao.insertBatch(records.map(ParkingRecordMapper.toMap).toList());
  }
}
