import 'pricing_type.dart';

/// Datos para registrar un ingreso.
///
/// El tipo puede ser uno existente ([vehicleTypeId]) o uno nuevo creado al
/// vuelo ([customType]); nunca ambos.
class CheckInRequest {
  const CheckInRequest({
    this.vehicleTypeId,
    this.customType,
    required this.plate,
    required this.personName,
    this.cedula,
  });

  final int? vehicleTypeId;
  final NewVehicleType? customType;
  final String plate;
  final String personName;
  final String? cedula;
}

/// Tipo de vehículo que se crea durante el check-in.
class NewVehicleType {
  const NewVehicleType({
    required this.name,
    required this.pricingType,
    required this.price,
  });

  final String name;
  final PricingType pricingType;
  final double price;
}
