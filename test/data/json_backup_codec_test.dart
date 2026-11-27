import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:parking_admin/core/error/app_exception.dart';
import 'package:parking_admin/data/backup/csv_backup_codec.dart';
import 'package:parking_admin/data/backup/json_backup_codec.dart';
import 'package:parking_admin/domain/entities/parking_record.dart';
import 'package:parking_admin/domain/entities/pricing_type.dart';
import 'package:parking_admin/domain/entities/vehicle_type.dart';
import 'package:parking_admin/domain/services/backup_codec.dart';

void main() {
  const codec = JsonBackupCodec();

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

  test('codifica y decodifica un respaldo completo', () {
    final json = codec.encode(records: records, types: types);
    final payload = codec.decode(json);

    final root = jsonDecode(json) as Map<String, dynamic>;
    expect(root['format'], JsonBackupCodec.formatMarker);
    expect(root['schemaVersion'], JsonBackupCodec.schemaVersion);
    expect(root['exportedAt'], isA<String>());

    expect(payload.types, hasLength(2));
    expect(payload.types.first.name, 'Carro');
    expect(payload.types.first.pricingType, PricingType.perHour);
    expect(payload.types.first.price, 5000);
    expect(payload.types.first.isDefault, isTrue);
    expect(payload.types.last.isCustom, isTrue);

    expect(payload.records, hasLength(2));
    final first = payload.records.first;
    expect(first.plate, 'ABC123');
    expect(first.personName, 'Ana, "La Jefa"');
    expect(first.checkIn, checkIn);
    expect(first.checkOut, checkOut);
    expect(first.totalAmount, 15000);
    expect(first.isActive, isFalse);
    // El id original no se conserva: la base asigna uno nuevo al importar.
    expect(first.id, isNull);

    final second = payload.records.last;
    expect(second.checkOut, isNull);
    expect(second.isActive, isTrue);
    expect(second.totalAmount, isNull);
    expect(second.plate, isNull);
  });

  test('ignora filas inválidas y campos faltantes', () {
    const json = '''
{
  "vehicleTypes": [
    { "id": 1, "name": "Carro", "pricingType": "per_hour", "price": 5000 },
    { "id": 2, "name": "  ", "pricingType": "per_day", "price": 1000 },
    { "id": 3, "name": "Sin precio" }
  ],
  "records": [
    {
      "vehicleTypeId": 1,
      "personName": "Ana",
      "checkIn": "2026-06-15T10:00:00.000"
    },
    { "vehicleTypeId": "no-numero", "personName": "X", "checkIn": "2026-06-15" },
    { "vehicleTypeId": 1, "personName": "  ", "checkIn": "2026-06-15" }
  ]
}
''';

    final payload = codec.decode(json);

    expect(payload.types, hasLength(1));
    expect(payload.types.single.name, 'Carro');
    expect(payload.records, hasLength(1));
    expect(payload.records.single.personName, 'Ana');
  });

  test('mantiene tipos de cobro desconocidos', () {
    const json = '''
{
  "vehicleTypes": [
    { "id": 1, "name": "Raro", "pricingType": "tarifa_vieja", "price": 1000 }
  ],
  "records": []
}
''';

    final payload = codec.decode(json);

    expect(payload.types.single.pricingType, PricingType.unknown);
    expect(payload.records, isEmpty);
  });

  test('acepta números y booleanos como texto', () {
    const json = '''
{
  "vehicleTypes": [
    { "id": "7", "name": "Moto", "pricingType": "per_minute", "price": "100", "isCustom": 1 }
  ],
  "records": [
    { "vehicleTypeId": "7", "personName": "Luis", "checkIn": "2026-06-15T10:00:00.000", "totalAmount": "500" }
  ]
}
''';

    final payload = codec.decode(json);

    expect(payload.types.single.id, 7);
    expect(payload.types.single.price, 100);
    expect(payload.types.single.isCustom, isTrue);
    expect(payload.records.single.vehicleTypeId, 7);
    expect(payload.records.single.totalAmount, 500);
  });

  test('un objeto sin listas produce un respaldo vacío', () {
    final payload = codec.decode('{}');

    expect(payload.types, isEmpty);
    expect(payload.records, isEmpty);
  });

  test('falla si el contenido no es un JSON válido', () {
    expect(
      () => codec.decode('{ "records": [ '),
      throwsA(isA<BackupException>()),
    );
  });

  test('falla si la raíz no es un objeto', () {
    expect(
      () => codec.decode('[1, 2, 3]'),
      throwsA(isA<BackupException>()),
    );
  });

  group('BackupCodecRegistry', () {
    final registry = BackupCodecRegistry([
      const JsonBackupCodec(),
      const CsvBackupCodec(),
    ]);

    test('resuelve el codec por formato', () {
      expect(registry.forFormat(BackupFormat.json), isA<JsonBackupCodec>());
      expect(registry.forFormat(BackupFormat.csv), isA<CsvBackupCodec>());
    });

    test('detecta JSON, CSV y BOM', () {
      expect(registry.detect('{"records": []}'), isA<JsonBackupCodec>());
      expect(registry.detect('  {"records": []}'), isA<JsonBackupCodec>());
      expect(registry.detect('\uFEFF{"records": []}'), isA<JsonBackupCodec>());
      expect(registry.detect('__TIPO__,id'), isA<CsvBackupCodec>());
      expect(registry.detect('contenido,libre'), isA<CsvBackupCodec>());
    });
  });

  test('los formatos exponen extensión y etiqueta', () {
    expect(BackupFormat.json.extension, 'json');
    expect(BackupFormat.json.label, 'JSON');
    expect(BackupFormat.csv.extension, 'csv');
    expect(BackupFormat.csv.label, 'CSV');
  });
}
