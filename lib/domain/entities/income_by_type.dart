/// Ingresos agrupados por tipo de vehículo.
class IncomeByType {
  const IncomeByType({
    required this.typeName,
    required this.count,
    required this.total,
  });

  final String typeName;
  final int count;
  final double total;
}
