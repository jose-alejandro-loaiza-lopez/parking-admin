import '../../core/error/app_exception.dart';
import '../../core/result/result.dart';
import '../../core/utils/clock.dart';
import '../entities/parking_record.dart';
import '../entities/vehicle_type.dart';
import '../repositories/parking_repository.dart';
import '../services/pricing_strategy.dart';

/// Resultado de procesar una salida.
class CheckOutResult {
  const CheckOutResult({required this.record, required this.amount});

  final ParkingRecord record;
  final double amount;
}

/// Calcula el cobro y cierra un registro de parqueo.
class ProcessCheckOut {
  ProcessCheckOut({
    required ParkingRepository parkingRepository,
    required PricingService pricingService,
    Clock clock = systemClock,
  })  : _parkingRepository = parkingRepository,
        _pricingService = pricingService,
        _clock = clock;

  final ParkingRepository _parkingRepository;
  final PricingService _pricingService;
  final Clock _clock;

  Future<Result<CheckOutResult>> call({
    required ParkingRecord record,
    required VehicleType vehicleType,
  }) async {
    if (!record.isActive) {
      return const Failure(
        ValidationException('El vehículo ya fue retirado'),
      );
    }

    try {
      final now = _clock();
      final amount = _pricingService.calculate(
        record,
        vehicleType,
        now: now,
      );

      final updated = record.copyWith(
        checkOut: now,
        totalAmount: amount,
        isActive: false,
      );

      await _parkingRepository.update(updated);
      return Success(CheckOutResult(record: updated, amount: amount));
    } on AppException catch (error) {
      return Failure(error);
    } catch (_) {
      return const Failure(StorageException());
    }
  }
}
