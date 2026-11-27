import 'package:flutter_test/flutter_test.dart';
import 'package:parking_admin/data/backup/csv_backup_codec.dart';
import 'package:parking_admin/domain/entities/parking_record.dart';
import 'package:parking_admin/domain/entities/pricing_type.dart';
import 'package:parking_admin/domain/entities/vehicle_type.dart';

void main() {
  const codec = CsvBackupCodec();

  test('codifica y decodifica un respaldo completo', () {
    final checkIn = DateTime(2026, 6, 15, 8, 30);
    final checkOut = DateTime(2026, 6, 15, 10, 45);

    const types = [
      VehicleType(
        id: 1,
        name: 'Carro',
        pricingType: PricingType.perHour,
        price: 5000,
        isDefault: true,
      ),
      VehicleType(
        id: 2,
        name: 'Bus',
        pricingType: PricingType.perDay,
        price: 12000,
        isCustom: true,
      ),
    ];

    final records = [
      ParkingRecord(
        id: 10,
        vehicleTypeId: 1,
        plate: 'ABC123',
        personName: 'Ana, "La Jefa"',
        cedula: '123',
        checkIn: checkIn,
        checkOut: checkOut,
        totalAmount: 15000,
        isActive: false,
      ),
      ParkingRecord(
        vehicleTypeId: 2,
        personName: 'Sin salida',
        checkIn: checkIn,
      ),
    ];

    final csv = codec.encode(records: records, types: types);
    final payload = codec.decode(csv);

    expect(payload.types, hasLength(2));
    expect(payload.types.first.name, 'Carro');
    expect(payload.types.first.pricingType, PricingType.perHour);
    expect(payload.types.last.isCustom, isTrue);

    expect(payload.records, hasLength(2));
    final first = payload.records.first;
    expect(first.plate, 'ABC123');
    expect(first.personName, 'Ana, "La Jefa"');
    expect(first.checkIn, checkIn);
    expect(first.checkOut, checkOut);
    expect(first.totalAmount, 15000);
    expect(first.isActive, isFalse);

    final second = payload.records.last;
    expect(second.checkOut, isNull);
    expect(second.isActive, isTrue);
    expect(second.totalAmount, isNull);
  });

  test('ignora filas incompletas o inválidas', () {
    const csv = '__TIPO__,id,name,pricing_type,price,is_custom,is_default\r\n'
        '__TIPO__,1,Carro,per_hour,5000,0,1\r\n'
        '__REG__,vehicle_type_id,plate,person_name,cedula,check_in,check_out,total\r\n'
        '__REG__,1,ABC123,Ana,,2026-06-15T10:00:00.000,,\r\n'
        '__REG__,1,BAD,,\r\n'
        '__REG__,no-numero,XYZ,Ana,,fecha-invalida,,\r\n';

    final payload = codec.decode(csv);

    expect(payload.types, hasLength(1));
    expect(payload.records, hasLength(1));
    expect(payload.records.single.personName, 'Ana');
  });

  test('mantiene tipos de cobro desconocidos sin romper el parseo', () {
    const csv = '__TIPO__,id,name,pricing_type,price,is_custom,is_default\r\n'
        '__TIPO__,1,Raro,tarifa_vieja,1000,0,0\r\n'
        '__REG__,vehicle_type_id,plate,person_name,cedula,check_in,check_out,total\r\n';

    final payload = codec.decode(csv);

    expect(payload.types.single.pricingType, PricingType.unknown);
    expect(payload.records, isEmpty);
  });

  test('un CSV vacío produce un respaldo vacío', () {
    final payload = codec.decode('');

    expect(payload.types, isEmpty);
    expect(payload.records, isEmpty);
  });

  test('PricingType.fromDb resuelve los valores persistidos', () {
    expect(PricingType.fromDb('per_hour'), PricingType.perHour);
    expect(PricingType.fromDb('per_minute'), PricingType.perMinute);
    expect(PricingType.fromDb('per_day'), PricingType.perDay);
    expect(PricingType.fromDb('flat_rate'), PricingType.flatRate);
    expect(PricingType.fromDb(null), PricingType.unknown);
    expect(PricingType.fromDb('otro'), PricingType.unknown);
  });
}
