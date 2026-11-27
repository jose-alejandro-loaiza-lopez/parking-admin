import '../local/app_database.dart';

/// Acceso a la tabla `parking_records`.
///
/// Cada método equivale a una sola consulta, salvo los lotes explícitos. Las
/// agregaciones que antes eran dos consultas ahora se resuelven en una.
class ParkingRecordDao {
  ParkingRecordDao(this._database);

  final AppDatabase _database;

  Future<List<Map<String, Object?>>> getActive() async {
    final db = await _database.database;
    return db.query(
      'parking_records',
      where: 'is_active = 1',
      orderBy: 'check_in DESC',
    );
  }

  Future<List<Map<String, Object?>>> getAll() async {
    final db = await _database.database;
    return db.query('parking_records', orderBy: 'check_in DESC');
  }

  Future<List<Map<String, Object?>>> getByDateRange(
    DateTime start,
    DateTime end,
  ) async {
    final db = await _database.database;
    return db.query(
      'parking_records',
      where: 'check_in >= ? AND check_in <= ?',
      whereArgs: [start.toIso8601String(), end.toIso8601String()],
      orderBy: 'check_in DESC',
    );
  }

  Future<List<Map<String, Object?>>> getCompletedInRange(
    DateTime start,
    DateTime end,
  ) async {
    final db = await _database.database;
    return db.query(
      'parking_records',
      where: 'is_active = 0 AND check_out >= ? AND check_out <= ?',
      whereArgs: [start.toIso8601String(), end.toIso8601String()],
      orderBy: 'check_out DESC',
    );
  }

  /// Cantidad e ingresos del rango en una única consulta.
  Future<Map<String, Object?>> getSummary(
    DateTime start,
    DateTime end,
  ) async {
    final db = await _database.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) AS count, COALESCE(SUM(total_amount), 0) AS total '
      'FROM parking_records '
      'WHERE is_active = 0 AND check_out >= ? AND check_out <= ?',
      [start.toIso8601String(), end.toIso8601String()],
    );
    return result.first;
  }

  Future<List<Map<String, Object?>>> getIncomeByType(
    DateTime start,
    DateTime end,
  ) async {
    final db = await _database.database;
    return db.rawQuery(
      'SELECT vt.name AS name, COUNT(pr.id) AS count, '
      'COALESCE(SUM(pr.total_amount), 0) AS total '
      'FROM parking_records pr '
      'JOIN vehicle_types vt ON pr.vehicle_type_id = vt.id '
      'WHERE pr.is_active = 0 AND pr.check_out >= ? AND pr.check_out <= ? '
      'GROUP BY vt.name',
      [start.toIso8601String(), end.toIso8601String()],
    );
  }

  /// Columnas mínimas para deduplicar una importación.
  Future<List<Map<String, Object?>>> getIdentityColumns() async {
    final db = await _database.database;
    return db.query(
      'parking_records',
      columns: ['plate', 'check_in', 'check_out'],
    );
  }

  Future<int> insert(Map<String, Object?> map) async {
    final db = await _database.database;
    return db.insert('parking_records', map);
  }

  Future<int> update(Map<String, Object?> map, int id) async {
    final db = await _database.database;
    return db.update(
      'parking_records',
      map,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> delete(int id) async {
    final db = await _database.database;
    return db.delete('parking_records', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> clearAll() async {
    final db = await _database.database;
    await db.rawDelete('DELETE FROM parking_records');
  }

  /// Inserta todo en un solo lote (una transacción).
  Future<void> insertBatch(List<Map<String, Object?>> maps) async {
    if (maps.isEmpty) return;
    final db = await _database.database;
    final batch = db.batch();
    for (final map in maps) {
      batch.insert('parking_records', map);
    }
    await batch.commit(noResult: true);
  }
}
