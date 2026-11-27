import '../../core/error/app_exception.dart';
import '../../core/result/result.dart';
import '../../domain/entities/parking_record.dart';
import '../../domain/entities/vehicle_type.dart';
import '../../domain/services/pricing_strategy.dart';
import '../../domain/usecases/process_check_out.dart';
import 'base_controller.dart';

/// Estado de la pantalla de salida y cobro.
class CheckOutController extends BaseController {
  CheckOutController({
    required ProcessCheckOut processCheckOut,
    required PricingService pricingService,
    required this.record,
    required this.vehicleType,
    DateTime? now,
  })  : _processCheckOut = processCheckOut,
        _pricingService = pricingService,
        _now = now ?? DateTime.now();

  final ProcessCheckOut _processCheckOut;
  final PricingService _pricingService;
  final DateTime _now;

  final ParkingRecord record;
  final VehicleType vehicleType;

  bool _isSubmitting = false;

  bool get isSubmitting => _isSubmitting;

  /// Vista previa del cobro, calculada sin tocar la base de datos.
  late final double amount = _pricingService.calculate(
    record,
    vehicleType,
    now: _now,
  );

  Future<Result<CheckOutResult>> confirm() async {
    if (_isSubmitting) {
      return const Failure(
        ValidationException('La salida ya se está procesando'),
      );
    }

    _isSubmitting = true;
    notify();

    final result = await _processCheckOut(
      record: record,
      vehicleType: vehicleType,
    );

    _isSubmitting = false;
    notify();
    return result;
  }
}
