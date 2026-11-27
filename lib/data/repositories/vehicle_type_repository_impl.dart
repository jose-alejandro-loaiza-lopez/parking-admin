import '../../domain/entities/vehicle_type.dart';
import '../../domain/repositories/vehicle_type_repository.dart';
import '../local/vehicle_type_dao.dart';
import '../mappers/entity_mappers.dart';

/// Implementación SQLite del catálogo de tipos de vehículo.
class VehicleTypeRepositoryImpl implements VehicleTypeRepository {
  VehicleTypeRepositoryImpl(this._dao);

  final VehicleTypeDao _dao;

  @override
  Future<List<VehicleType>> getAll() async {
    final rows = await _dao.getAll();
    return rows.map(VehicleTypeMapper.fromMap).toList();
  }

  @override
  Future<int> add(VehicleType type) {
    return _dao.insert(VehicleTypeMapper.toMap(type));
  }

  @override
  Future<void> update(VehicleType type) async {
    final id = type.id;
    if (id == null) {
      throw ArgumentError('El tipo debe tener id para actualizarse');
    }
    await _dao.update(VehicleTypeMapper.toMap(type), id);
  }

  @override
  Future<void> delete(int id) => _dao.delete(id);

  @override
  Future<List<int>> addAll(List<VehicleType> types) {
    return _dao.insertBatch(types.map(VehicleTypeMapper.toMap).toList());
  }
}
