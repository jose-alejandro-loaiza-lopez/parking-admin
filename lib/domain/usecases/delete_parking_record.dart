import '../../core/error/app_exception.dart';
import '../../core/result/result.dart';
import '../repositories/parking_repository.dart';

/// Elimina un registro del historial.
class DeleteParkingRecord {
  DeleteParkingRecord({required ParkingRepository parkingRepository})
      : _parkingRepository = parkingRepository;

  final ParkingRepository _parkingRepository;

  Future<Result<void>> call(int id) async {
    try {
      await _parkingRepository.delete(id);
      return const Success(null);
    } catch (_) {
      return const Failure(
        StorageException('No se pudo eliminar el registro'),
      );
    }
  }
}
