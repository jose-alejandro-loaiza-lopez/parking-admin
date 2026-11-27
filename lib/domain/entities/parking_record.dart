/// Registro de ingreso/salida de un vehículo.
class ParkingRecord {
  const ParkingRecord({
    this.id,
    required this.vehicleTypeId,
    this.plate,
    required this.personName,
    this.cedula,
    required this.checkIn,
    this.checkOut,
    this.totalAmount,
    this.isActive = true,
  });

  final int? id;
  final int vehicleTypeId;
  final String? plate;
  final String personName;
  final String? cedula;
  final DateTime checkIn;
  final DateTime? checkOut;
  final double? totalAmount;
  final bool isActive;

  /// Duración calculada contra un instante dado (inyectable en pruebas).
  Duration durationAt(DateTime now) => (checkOut ?? now).difference(checkIn);

  Duration get duration => durationAt(DateTime.now());

  /// Texto normalizado usado por el buscador de la interfaz.
  String get searchableText => [plate, personName, cedula]
      .whereType<String>()
      .join(' ')
      .toLowerCase();

  bool matchesQuery(String query) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return true;
    return searchableText.contains(normalized);
  }

  /// Identidad lógica usada para no duplicar registros al importar.
  String get identityKey => identityKeyOf(
        plate: plate,
        checkIn: checkIn,
        checkOut: checkOut,
      );

  static String identityKeyOf({
    required String? plate,
    required DateTime checkIn,
    required DateTime? checkOut,
  }) {
    return '${plate ?? ''}|${checkIn.toIso8601String()}|'
        '${checkOut?.toIso8601String() ?? ''}';
  }

  ParkingRecord copyWith({
    int? id,
    int? vehicleTypeId,
    String? plate,
    String? personName,
    String? cedula,
    DateTime? checkIn,
    DateTime? checkOut,
    double? totalAmount,
    bool? isActive,
  }) {
    return ParkingRecord(
      id: id ?? this.id,
      vehicleTypeId: vehicleTypeId ?? this.vehicleTypeId,
      plate: plate ?? this.plate,
      personName: personName ?? this.personName,
      cedula: cedula ?? this.cedula,
      checkIn: checkIn ?? this.checkIn,
      checkOut: checkOut ?? this.checkOut,
      totalAmount: totalAmount ?? this.totalAmount,
      isActive: isActive ?? this.isActive,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ParkingRecord &&
        other.id == id &&
        other.vehicleTypeId == vehicleTypeId &&
        other.plate == plate &&
        other.personName == personName &&
        other.cedula == cedula &&
        other.checkIn == checkIn &&
        other.checkOut == checkOut &&
        other.totalAmount == totalAmount &&
        other.isActive == isActive;
  }

  @override
  int get hashCode => Object.hash(
        id,
        vehicleTypeId,
        plate,
        personName,
        cedula,
        checkIn,
        checkOut,
        totalAmount,
        isActive,
      );
}
