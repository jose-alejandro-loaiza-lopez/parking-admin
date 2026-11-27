import 'package:flutter_test/flutter_test.dart';
import 'package:parking_admin/data/mappers/entity_mappers.dart';
import 'package:parking_admin/domain/entities/parking_record.dart';
import 'package:parking_admin/domain/entities/pricing_type.dart';
import 'package:parking_admin/domain/entities/vehicle_type.dart';

void main() {
  test('mapea un tipo de vehículo de ida y vuelta', () {
    const type = VehicleType(
      id: 3,
      name: 'Moto',
      pricingType: PricingType.perMinute,
      price: 100,
      isCustom: true,
      isDefault: false,
    );

    final map = VehicleTypeMapper.toMap(type);
    final restored = VehicleTypeMapper.fromMap(map);

    expect(map['pricing_type'], 'per_minute');
    expect(map['is_custom'], 1);
    expect(restored, type);
  });

  test('mapea un registro completo', () {
    final record = ParkingRecord(
      id: 5,
      vehicleTypeId: 3,
      plate: 'ABC123',
      personName: 'Ana',
      cedula: '999',
      checkIn: DateTime(2026, 6, 15, 10),
      checkOut: DateTime(2026, 6, 15, 11),
      totalAmount: 5000,
      isActive: false,
    );

    final map = ParkingRecordMapper.toMap(record);
    final restored = ParkingRecordMapper.fromMap(map);

    expect(restored, record);
    expect(map['is_active'], 0);
  });

  test('mapea un registro activo con campos opcionales nulos', () {
    final record = ParkingRecord(
      vehicleTypeId: 1,
      personName: 'Pedro',
      checkIn: DateTime(2026, 6, 15, 10),
    );

    final map = ParkingRecordMapper.toMap(record);
    final restored = ParkingRecordMapper.fromMap(map);

    expect(restored.plate, isNull);
    expect(restored.cedula, isNull);
    expect(restored.checkOut, isNull);
    expect(restored.totalAmount, isNull);
    expect(restored.isActive, isTrue);
    expect(map['is_active'], 1);
  });
}
