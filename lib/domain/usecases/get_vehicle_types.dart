import '../entities/vehicle_type.dart';
import '../repositories/vehicle_type_repository.dart';

/// Devuelve el catálogo de tipos de vehículo.
class GetVehicleTypes {
  GetVehicleTypes({required VehicleTypeRepository vehicleTypeRepository})
      : _vehicleTypeRepository = vehicleTypeRepository;

  final VehicleTypeRepository _vehicleTypeRepository;

  Future<List<VehicleType>> call() => _vehicleTypeRepository.getAll();
}
