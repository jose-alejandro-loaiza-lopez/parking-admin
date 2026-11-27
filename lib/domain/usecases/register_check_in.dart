import '../../core/error/app_exception.dart';
import '../../core/result/result.dart';
import '../../core/utils/clock.dart';
import '../entities/check_in_request.dart';
import '../entities/parking_record.dart';
import '../entities/vehicle_type.dart';
import '../repositories/parking_repository.dart';
import '../repositories/vehicle_type_repository.dart';

/// Registra el ingreso de un vehículo, creando el tipo si es necesario.
class RegisterCheckIn {
  RegisterCheckIn({
    required ParkingRepository parkingRepository,
    required VehicleTypeRepository vehicleTypeRepository,
    Clock clock = systemClock,
  })  : _parkingRepository = parkingRepository,
        _vehicleTypeRepository = vehicleTypeRepository,
        _clock = clock;

  final ParkingRepository _parkingRepository;
  final VehicleTypeRepository _vehicleTypeRepository;
  final Clock _clock;

  Future<Result<ParkingRecord>> call(CheckInRequest request) async {
    final personName = request.personName.trim();
    if (personName.isEmpty) {
      return const Failure(ValidationException('Ingrese el nombre'));
    }

    try {
      final vehicleTypeId = await _resolveVehicleTypeId(request);
      if (vehicleTypeId == null) {
        return const Failure(
          ValidationException('Seleccione el tipo de vehículo'),
        );
      }

      final plate = request.plate.trim();
      final cedula = request.cedula?.trim();

      final record = ParkingRecord(
        vehicleTypeId: vehicleTypeId,
        plate: plate.isEmpty ? null : plate.toUpperCase(),
        personName: personName,
        cedula: cedula == null || cedula.isEmpty ? null : cedula,
        checkIn: _clock(),
      );

      final id = await _parkingRepository.add(record);
      return Success(record.copyWith(id: id));
    } on AppException catch (error) {
      return Failure(error);
    } catch (_) {
      return const Failure(StorageException());
    }
  }

  Future<int?> _resolveVehicleTypeId(CheckInRequest request) async {
    final custom = request.customType;
    if (custom == null) return request.vehicleTypeId;

    final name = custom.name.trim();
    if (name.isEmpty) {
      throw const ValidationException('Ingrese el nombre del tipo');
    }
    if (custom.price < 0) {
      throw const ValidationException('Ingrese un precio válido');
    }

    return _vehicleTypeRepository.add(
      VehicleType(
        name: name,
        pricingType: custom.pricingType,
        price: custom.price,
        isCustom: true,
      ),
    );
  }
}
