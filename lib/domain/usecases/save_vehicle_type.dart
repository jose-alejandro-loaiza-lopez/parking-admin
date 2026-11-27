import '../../core/error/app_exception.dart';
import '../../core/result/result.dart';
import '../entities/vehicle_type.dart';
import '../repositories/vehicle_type_repository.dart';

/// Crea o actualiza un tipo de vehículo validando sus datos.
class SaveVehicleType {
  SaveVehicleType({required VehicleTypeRepository vehicleTypeRepository})
      : _vehicleTypeRepository = vehicleTypeRepository;

  final VehicleTypeRepository _vehicleTypeRepository;

  Future<Result<VehicleType>> call(VehicleType type) async {
    final name = type.name.trim();
    if (name.isEmpty) {
      return const Failure(ValidationException('Ingrese el nombre'));
    }
    if (type.price < 0) {
      return const Failure(ValidationException('Ingrese un precio válido'));
    }

    final normalized = type.copyWith(name: name);

    try {
      if (normalized.id == null) {
        final id = await _vehicleTypeRepository.add(normalized);
        return Success(normalized.copyWith(id: id));
      }
      await _vehicleTypeRepository.update(normalized);
      return Success(normalized);
    } on AppException catch (error) {
      return Failure(error);
    } catch (_) {
      return const Failure(StorageException());
    }
  }
}
