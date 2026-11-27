import '../../domain/entities/report_data.dart';
import '../../domain/usecases/get_report.dart';
import 'base_controller.dart';

/// Estado de la pantalla de reportes.
class ReportsController extends BaseController {
  ReportsController({
    required GetReport getReport,
    DateTime? initialDate,
  }) : _getReport = getReport {
    final now = initialDate ?? DateTime.now();
    _startDate = DateTime(now.year, now.month, 1);
    _endDate =
        DateTime(now.year, now.month + 1, 1).subtract(const Duration(seconds: 1));
  }

  final GetReport _getReport;

  late DateTime _startDate;
  late DateTime _endDate;

  ReportData _data = const ReportData.empty();

  DateTime get startDate => _startDate;

  DateTime get endDate => _endDate;

  ReportData get data => _data;

  Future<void> load() async {
    beginLoad();
    try {
      final data = await _getReport(start: _startDate, end: _endDate);
      if (isDisposed) return;
      _data = data;
      finishLoad();
    } catch (_) {
      failLoad('No se pudo cargar el reporte');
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

  void setCurrentMonth() {
    final now = DateTime.now();
    _startDate = DateTime(now.year, now.month, 1);
    _endDate =
        DateTime(now.year, now.month + 1, 1).subtract(const Duration(seconds: 1));
    load();
  }
}
