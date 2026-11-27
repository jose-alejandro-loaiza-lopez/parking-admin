import 'parking_record.dart';
import 'period_summary.dart';
import 'vehicle_type.dart';

/// Datos agregados de la pantalla principal.
class DashboardData {
  const DashboardData({
    required this.activeRecords,
    required this.vehicleTypesById,
    required this.today,
  });

  const DashboardData.empty()
      : activeRecords = const [],
        vehicleTypesById = const {},
        today = const PeriodSummary.empty();

  final List<ParkingRecord> activeRecords;
  final Map<int, VehicleType> vehicleTypesById;
  final PeriodSummary today;

  int get activeCount => activeRecords.length;

  String typeNameFor(ParkingRecord record) =>
      vehicleTypesById[record.vehicleTypeId]?.name ?? 'N/A';
}
