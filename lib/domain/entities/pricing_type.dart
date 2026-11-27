/// Forma en que se cobra un tipo de vehículo.
enum PricingType {
  perHour('per_hour', 'Por hora'),
  perMinute('per_minute', 'Por minuto'),
  perDay('per_day', 'Por día'),
  flatRate('flat_rate', 'Tarifa única'),
  unknown('', 'Desconocido');

  const PricingType(this.dbValue, this.label);

  /// Valor con el que se persiste en la base de datos.
  final String dbValue;

  /// Texto para mostrar en la interfaz.
  final String label;

  static PricingType fromDb(String? value) {
    for (final type in values) {
      if (type != unknown && type.dbValue == value) return type;
    }
    return unknown;
  }
}
