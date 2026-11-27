import 'parking_record.dart';
import 'vehicle_type.dart';

/// Registros y catálogo de tipos para la pantalla de historial.
class HistoryData {
  const HistoryData({
    required this.records,
    required this.vehicleTypesById,
  });

  const HistoryData.empty()
      : records = const [],
        vehicleTypesById = const {};

  final List<ParkingRecord> records;
  final Map<int, VehicleType> vehicleTypesById;

  String typeNameFor(ParkingRecord record) =>
      vehicleTypesById[record.vehicleTypeId]?.name ?? 'N/A';
}
