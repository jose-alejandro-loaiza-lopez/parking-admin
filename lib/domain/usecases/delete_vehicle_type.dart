import '../../core/error/app_exception.dart';
import '../../core/result/result.dart';
import '../repositories/vehicle_type_repository.dart';

/// Elimina un tipo de vehículo del catálogo.
class DeleteVehicleType {
  DeleteVehicleType({required VehicleTypeRepository vehicleTypeRepository})
      : _vehicleTypeRepository = vehicleTypeRepository;

  final VehicleTypeRepository _vehicleTypeRepository;

  Future<Result<void>> call(int id) async {
    try {
      await _vehicleTypeRepository.delete(id);
      return const Success(null);
    } catch (_) {
      return const Failure(
        StorageException('No se pudo eliminar el tipo de vehículo'),
      );
    }
  }
}
