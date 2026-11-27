import '../entities/vehicle_type.dart';

/// Contrato de persistencia del catálogo de tipos de vehículo.
abstract interface class VehicleTypeRepository {
  Future<List<VehicleType>> getAll();

  Future<int> add(VehicleType type);

  Future<void> update(VehicleType type);

  Future<void> delete(int id);

  /// Inserta varios tipos y devuelve sus identificadores en el mismo orden.
  Future<List<int>> addAll(List<VehicleType> types);
}
