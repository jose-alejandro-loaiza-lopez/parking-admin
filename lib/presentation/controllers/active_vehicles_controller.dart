import '../../domain/entities/dashboard_data.dart';
import '../../domain/entities/parking_record.dart';
import '../../domain/usecases/get_dashboard.dart';
import 'base_controller.dart';

/// Estado de la pantalla de vehículos activos.
class ActiveVehiclesController extends BaseController {
  ActiveVehiclesController({required GetDashboard getDashboard})
      : _getDashboard = getDashboard;

  final GetDashboard _getDashboard;

  DashboardData _data = const DashboardData.empty();
  String _query = '';

  DashboardData get data => _data;

  String get query => _query;

  bool get isSearching => _query.trim().isNotEmpty;

  /// El filtro se aplica en memoria: buscar nunca vuelve a consultar la base.
  List<ParkingRecord> get visibleRecords {
    final records = _data.activeRecords;
    if (!isSearching) return records;
    return records.where((record) => record.matchesQuery(_query)).toList();
  }

  Future<void> load() async {
    beginLoad();
    try {
      final data = await _getDashboard();
      if (isDisposed) return;
      _data = data;
      finishLoad();
    } catch (_) {
      failLoad('No se pudieron cargar los vehículos activos');
    }
  }

  void search(String value) {
    if (_query == value) return;
    _query = value;
    notify();
  }
}
