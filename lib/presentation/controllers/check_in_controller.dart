import '../../core/error/app_exception.dart';
import '../../core/result/result.dart';
import '../../domain/entities/check_in_request.dart';
import '../../domain/entities/parking_record.dart';
import '../../domain/entities/pricing_type.dart';
import '../../domain/entities/vehicle_type.dart';
import '../../domain/services/vehicle_type_guesser.dart';
import '../../domain/usecases/get_vehicle_types.dart';
import '../../domain/usecases/register_check_in.dart';
import 'base_controller.dart';

/// Estado del formulario de registro de ingreso.
class CheckInController extends BaseController {
  CheckInController({
    required GetVehicleTypes getVehicleTypes,
    required RegisterCheckIn registerCheckIn,
    required VehicleTypeGuesser vehicleTypeGuesser,
  })  : _getVehicleTypes = getVehicleTypes,
        _registerCheckIn = registerCheckIn,
        _guesser = vehicleTypeGuesser;

  final GetVehicleTypes _getVehicleTypes;
  final RegisterCheckIn _registerCheckIn;
  final VehicleTypeGuesser _guesser;

  List<VehicleType> _types = const [];
  int? _selectedTypeId;
  bool _isCustomType = false;
  bool _userSelectedType = false;
  bool _isSubmitting = false;
  PricingType _customPricingType = PricingType.perHour;

  List<VehicleType> get types => _types;

  int? get selectedTypeId => _selectedTypeId;

  bool get isCustomType => _isCustomType;

  bool get isSubmitting => _isSubmitting;

  PricingType get customPricingType => _customPricingType;

  Future<void> loadTypes() async {
    beginLoad();
    try {
      final types = await _getVehicleTypes();
      if (isDisposed) return;
      _types = types;
      _selectedTypeId ??= _guessInitialType(types);
      finishLoad();
    } catch (_) {
      failLoad('No se pudieron cargar los tipos de vehículo');
    }
  }

  int? _guessInitialType(List<VehicleType> types) {
    final guessed = _guesser.guess(plate: '', types: types);
    if (guessed?.id != null) return guessed!.id;
    return types.isEmpty ? null : types.first.id;
  }

  void selectType(VehicleType type) {
    _selectedTypeId = type.id;
    _isCustomType = false;
    _userSelectedType = true;
    notify();
  }

  void selectCustomType() {
    _isCustomType = true;
    _selectedTypeId = null;
    _userSelectedType = true;
    notify();
  }

  void setCustomPricingType(PricingType type) {
    if (_customPricingType == type) return;
    _customPricingType = type;
    notify();
  }

  /// Autodetecta el tipo según la placa mientras el usuario no haya elegido uno.
  void onPlateChanged(String plate) {
    if (_userSelectedType || _isCustomType) return;

    final guessed = _guesser.guess(plate: plate, types: _types);
    if (guessed?.id != null && guessed!.id != _selectedTypeId) {
      _selectedTypeId = guessed.id;
      notify();
    }
  }

  Future<Result<ParkingRecord>> submit({
    required String plate,
    required String personName,
    String? cedula,
    String customName = '',
    String customPrice = '',
  }) async {
    if (_isSubmitting) {
      return const Failure(
        ValidationException('El registro ya se está guardando'),
      );
    }

    _isSubmitting = true;
    notify();

    final customType = _isCustomType
        ? NewVehicleType(
            name: customName,
            pricingType: _customPricingType,
            price: double.tryParse(customPrice.trim()) ?? -1,
          )
        : null;

    final result = await _registerCheckIn(
      CheckInRequest(
        vehicleTypeId: _isCustomType ? null : _selectedTypeId,
        customType: customType,
        plate: plate,
        personName: personName,
        cedula: cedula,
      ),
    );

    _isSubmitting = false;
    notify();
    return result;
  }
}
