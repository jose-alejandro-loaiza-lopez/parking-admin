import 'income_by_type.dart';
import 'period_summary.dart';

/// Datos agregados de la pantalla de reportes.
class ReportData {
  const ReportData({
    required this.summary,
    required this.incomeByType,
  });

  const ReportData.empty()
      : summary = const PeriodSummary.empty(),
        incomeByType = const [];

  final PeriodSummary summary;
  final List<IncomeByType> incomeByType;
}
