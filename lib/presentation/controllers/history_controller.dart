import '../../core/error/app_exception.dart';
import '../../core/result/result.dart';
import '../../domain/entities/history_data.dart';
import '../../domain/entities/parking_record.dart';
import '../../domain/usecases/delete_parking_record.dart';
import '../../domain/usecases/get_history.dart';
import 'base_controller.dart';

/// Estado de la pantalla de historial.
class HistoryController extends BaseController {
  HistoryController({
    required GetHistory getHistory,
    required DeleteParkingRecord deleteParkingRecord,
    DateTime? initialDate,
  })  : _getHistory = getHistory,
        _deleteParkingRecord = deleteParkingRecord {
    final now = initialDate ?? DateTime.now();
    _startDate = DateTime(now.year, now.month, now.day);
    _endDate = DateTime(now.year, now.month, now.day, 23, 59, 59);
  }

  final GetHistory _getHistory;
  final DeleteParkingRecord _deleteParkingRecord;

  late DateTime _startDate;
  late DateTime _endDate;

  HistoryData _data = const HistoryData.empty();
  String _query = '';

  DateTime get startDate => _startDate;

  DateTime get endDate => _endDate;

  HistoryData get data => _data;

  String get query => _query;

  List<ParkingRecord> get visibleRecords {
    if (_query.trim().isEmpty) return _data.records;
    return _data.records
        .where((record) => record.matchesQuery(_query))
        .toList();
  }

  Future<void> load() async {
    beginLoad();
    try {
      final data = await _getHistory(start: _startDate, end: _endDate);
      if (isDisposed) return;
      _data = data;
      finishLoad();
    } catch (_) {
      failLoad('No se pudo cargar el historial');
    }
  }

  void setStartDate(DateTime date) {
    _startDate = DateTime(date.year, date.month, date.day);
    if (_startDate.isAfter(_endDate)) {
      _endDate = DateTime(date.year, date.month, date.day, 23, 59, 59);
    }
    load();
  }

  void setEndDate(DateTime date) {
    _endDate = DateTime(date.year, date.month, date.day, 23, 59, 59);
    load();
  }

  void search(String value) {
    if (_query == value) return;
    _query = value;
    notify();
  }

  Future<Result<void>> delete(ParkingRecord record) async {
    final id = record.id;
    if (id == null) {
      return const Failure(
        ValidationException('El registro no se puede eliminar'),
      );
    }

    final result = await _deleteParkingRecord(id);
    if (result.isSuccess) {
      await load();
    }
    return result;
  }
}
