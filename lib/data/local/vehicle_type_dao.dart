import '../local/app_database.dart';

/// Acceso a la tabla `vehicle_types`.
class VehicleTypeDao {
  VehicleTypeDao(this._database);

  final AppDatabase _database;

  Future<List<Map<String, Object?>>> getAll() async {
    final db = await _database.database;
    return db.query('vehicle_types', orderBy: 'name ASC');
  }

  Future<int> insert(Map<String, Object?> map) async {
    final db = await _database.database;
    return db.insert('vehicle_types', map);
  }

  Future<int> update(Map<String, Object?> map, int id) async {
    final db = await _database.database;
    return db.update(
      'vehicle_types',
      map,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> delete(int id) async {
    final db = await _database.database;
    return db.delete('vehicle_types', where: 'id = ?', whereArgs: [id]);
  }

  /// Inserta varios tipos en un solo lote y devuelve sus ids en orden.
  Future<List<int>> insertBatch(List<Map<String, Object?>> maps) async {
    if (maps.isEmpty) return const [];
    final db = await _database.database;
    final batch = db.batch();
    for (final map in maps) {
      batch.insert('vehicle_types', map);
    }
    final results = await batch.commit();
    return results.whereType<int>().toList();
  }
}
