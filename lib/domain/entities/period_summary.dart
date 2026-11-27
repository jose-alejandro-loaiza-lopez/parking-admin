/// Totales de un rango de fechas.
class PeriodSummary {
  const PeriodSummary({
    required this.totalIncome,
    required this.completedCount,
  });

  const PeriodSummary.empty()
      : totalIncome = 0,
        completedCount = 0;

  final double totalIncome;
  final int completedCount;
}
