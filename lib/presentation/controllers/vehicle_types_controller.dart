import '../../core/error/app_exception.dart';
import '../../core/result/result.dart';
import '../../domain/entities/vehicle_type.dart';
import '../../domain/usecases/delete_vehicle_type.dart';
import '../../domain/usecases/get_vehicle_types.dart';
import '../../domain/usecases/save_vehicle_type.dart';
import 'base_controller.dart';

/// Estado del catálogo de tipos de vehículo.
class VehicleTypesController extends BaseController {
  VehicleTypesController({
    required GetVehicleTypes getVehicleTypes,
    required SaveVehicleType saveVehicleType,
    required DeleteVehicleType deleteVehicleType,
  })  : _getVehicleTypes = getVehicleTypes,
        _saveVehicleType = saveVehicleType,
        _deleteVehicleType = deleteVehicleType;

  final GetVehicleTypes _getVehicleTypes;
  final SaveVehicleType _saveVehicleType;
  final DeleteVehicleType _deleteVehicleType;

  List<VehicleType> _types = const [];

  List<VehicleType> get types => _types;

  Future<void> load() async {
    beginLoad();
    try {
      final types = await _getVehicleTypes();
      if (isDisposed) return;
      _types = types;
      finishLoad();
    } catch (_) {
      failLoad('No se pudieron cargar los tipos de vehículo');
    }
  }

  Future<Result<VehicleType>> save(VehicleType type) async {
    final result = await _saveVehicleType(type);
    if (result.isSuccess) {
      await load();
    }
    return result;
  }

  Future<Result<void>> delete(VehicleType type) async {
    final id = type.id;
    if (id == null) {
      return const Failure(
        ValidationException('El tipo de vehículo no es válido'),
      );
    }

    final result = await _deleteVehicleType(id);
    if (result.isSuccess) {
      await load();
    }
    return result;
  }
}
