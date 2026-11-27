import '../entities/vehicle_type.dart';

/// Regla de negocio que deduce el tipo de vehículo a partir de la placa.
///
/// - Sin placa: bicicleta.
/// - Termina en número: carro.
/// - Termina en letra: moto.
class VehicleTypeGuesser {
  const VehicleTypeGuesser();

  VehicleType? guess({
    required String plate,
    required List<VehicleType> types,
  }) {
    final normalized = plate.trim();
    if (normalized.isEmpty) return _findByName(types, 'bicicleta');

    final last = normalized[normalized.length - 1];
    final code = last.codeUnitAt(0);
    final endsWithDigit = code >= 0x30 && code <= 0x39;

    return _findByName(types, endsWithDigit ? 'carro' : 'moto');
  }

  VehicleType? _findByName(List<VehicleType> types, String name) {
    for (final type in types) {
      if (type.name.toLowerCase() == name) return type;
    }
    return null;
  }
}
