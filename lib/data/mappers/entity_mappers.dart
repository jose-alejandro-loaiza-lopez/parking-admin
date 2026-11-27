import '../../domain/entities/parking_record.dart';
import '../../domain/entities/pricing_type.dart';
import '../../domain/entities/vehicle_type.dart';

/// Traducción entre entidades de dominio y filas de SQLite.
///
/// Mantiene a las entidades libres de detalles de persistencia.
class VehicleTypeMapper {
  const VehicleTypeMapper._();

  static VehicleType fromMap(Map<String, Object?> map) {
    return VehicleType(
      id: map['id'] as int?,
      name: map['name'] as String,
      pricingType: PricingType.fromDb(map['pricing_type'] as String?),
      price: (map['price'] as num).toDouble(),
      isCustom: (map['is_custom'] as int? ?? 0) == 1,
      isDefault: (map['is_default'] as int? ?? 0) == 1,
    );
  }

  static Map<String, Object?> toMap(VehicleType type) {
    return {
      'id': type.id,
      'name': type.name,
      'pricing_type': type.pricingType.dbValue,
      'price': type.price,
      'is_custom': type.isCustom ? 1 : 0,
      'is_default': type.isDefault ? 1 : 0,
    };
  }
}

class ParkingRecordMapper {
  const ParkingRecordMapper._();

  static ParkingRecord fromMap(Map<String, Object?> map) {
    final checkOut = map['check_out'] as String?;
    final total = map['total_amount'] as num?;

    return ParkingRecord(
      id: map['id'] as int?,
      vehicleTypeId: map['vehicle_type_id'] as int,
      plate: map['plate'] as String?,
      personName: map['person_name'] as String,
      cedula: map['cedula'] as String?,
      checkIn: DateTime.parse(map['check_in'] as String),
      checkOut: checkOut == null ? null : DateTime.parse(checkOut),
      totalAmount: total?.toDouble(),
      isActive: (map['is_active'] as int? ?? 1) == 1,
    );
  }

  static Map<String, Object?> toMap(ParkingRecord record) {
    return {
      'id': record.id,
      'vehicle_type_id': record.vehicleTypeId,
      'plate': record.plate,
      'person_name': record.personName,
      'cedula': record.cedula,
      'check_in': record.checkIn.toIso8601String(),
      'check_out': record.checkOut?.toIso8601String(),
      'total_amount': record.totalAmount,
      'is_active': record.isActive ? 1 : 0,
    };
  }
}
