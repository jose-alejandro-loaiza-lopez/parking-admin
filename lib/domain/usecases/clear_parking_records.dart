import '../../core/error/app_exception.dart';
import '../../core/result/result.dart';
import '../repositories/parking_repository.dart';

/// Borra todo el historial de parqueo.
class ClearParkingRecords {
  ClearParkingRecords({required ParkingRepository parkingRepository})
      : _parkingRepository = parkingRepository;

  final ParkingRepository _parkingRepository;

  Future<Result<void>> call() async {
    try {
      await _parkingRepository.clearAll();
      return const Success(null);
    } catch (_) {
      return const Failure(
        StorageException('No se pudieron borrar los registros'),
      );
    }
  }
}
