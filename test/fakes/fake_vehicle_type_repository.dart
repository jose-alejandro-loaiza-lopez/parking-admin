import 'package:parking_admin/domain/entities/vehicle_type.dart';
import 'package:parking_admin/domain/repositories/vehicle_type_repository.dart';

/// Doble en memoria del catálogo de tipos de vehículo.
class FakeVehicleTypeRepository implements VehicleTypeRepository {
  FakeVehicleTypeRepository({List<VehicleType> types = const []})
      : types = List<VehicleType>.of(types);

  final List<VehicleType> types;

  int getAllCalls = 0;
  int addCalls = 0;
  int updateCalls = 0;
  int deleteCalls = 0;
  int addAllCalls = 0;

  int _nextId = 50;

  @override
  Future<List<VehicleType>> getAll() async {
    getAllCalls++;
    return List<VehicleType>.of(types);
  }

  @override
  Future<int> add(VehicleType type) async {
    addCalls++;
    final id = type.id ?? _nextId++;
    types.add(type.copyWith(id: id));
    return id;
  }

  @override
  Future<void> update(VehicleType type) async {
    updateCalls++;
    final index = types.indexWhere((item) => item.id == type.id);
    if (index >= 0) types[index] = type;
  }

  @override
  Future<void> delete(int id) async {
    deleteCalls++;
    types.removeWhere((type) => type.id == id);
  }

  @override
  Future<List<int>> addAll(List<VehicleType> newTypes) async {
    addAllCalls++;
    final ids = <int>[];
    for (final type in newTypes) {
      final id = type.id ?? _nextId++;
      ids.add(id);
      types.add(type.copyWith(id: id));
    }
    return ids;
  }
}
