import 'package:flutter_test/flutter_test.dart';
import 'package:parking_admin/core/error/app_exception.dart';
import 'package:parking_admin/data/backup/csv_backup_codec.dart';
import 'package:parking_admin/data/backup/json_backup_codec.dart';
import 'package:parking_admin/domain/entities/parking_record.dart';
import 'package:parking_admin/domain/entities/pricing_type.dart';
import 'package:parking_admin/domain/entities/vehicle_type.dart';
import 'package:parking_admin/domain/services/backup_codec.dart';
import 'package:parking_admin/domain/usecases/export_backup.dart';
import 'package:parking_admin/domain/usecases/import_backup.dart';

import '../../fakes/fake_parking_repository.dart';
import '../../fakes/fake_vehicle_type_repository.dart';

void main() {
  final codecs = BackupCodecRegistry([
    const JsonBackupCodec(),
    const CsvBackupCodec(),
  ]);

  final checkIn = DateTime(2026, 6, 15, 8);
  final checkOut = DateTime(2026, 6, 15, 9);

  const car = VehicleType(
    id: 1,
    name: 'Carro',
    pricingType: PricingType.perHour,
    price: 5000,
    isDefault: true,
  );

  ParkingRecord completedRecord({
    int id = 1,
    String plate = 'ABC123',
    String personName = 'Ana',
    double total = 5000,
  }) {
    return ParkingRecord(
      id: id,
      vehicleTypeId: 1,
      plate: plate,
      personName: personName,
      checkIn: checkIn,
      checkOut: checkOut,
      totalAmount: total,
      isActive: false,
    );
  }

  group('ExportBackup', () {
    test('exporta todo el historial en JSON por defecto', () async {
      final parking = FakeParkingRepository(
        records: [completedRecord()],
      );
      final types = FakeVehicleTypeRepository(types: const [car]);

      final useCase = ExportBackup(
        parkingRepository: parking,
        vehicleTypeRepository: types,
        backupCodecs: codecs,
      );

      final result = await useCase();

      expect(result.isSuccess, isTrue);
      expect(result.valueOrNull, contains('"vehicleTypes"'));
      expect(result.valueOrNull, contains('"records"'));
      expect(result.valueOrNull, contains('ABC123'));
      expect(parking.getAllCalls, 1);
      expect(types.getAllCalls, 1);
    });

    test('exporta en CSV cuando se solicita explícitamente', () async {
      final parking = FakeParkingRepository(records: [completedRecord()]);

      final useCase = ExportBackup(
        parkingRepository: parking,
        vehicleTypeRepository: FakeVehicleTypeRepository(types: const [car]),
        backupCodecs: codecs,
      );

      final result = await useCase(format: BackupFormat.csv);

      expect(result.valueOrNull, contains('__TIPO__'));
      expect(result.valueOrNull, contains('__REG__'));
    });

    test('exporta solo los completados del rango indicado', () async {
      final parking = FakeParkingRepository(
        records: [
          completedRecord(plate: 'DENTRO'),
          ParkingRecord(
            id: 2,
            vehicleTypeId: 1,
            plate: 'ACTIVO',
            personName: 'Luis',
            checkIn: checkIn,
          ),
        ],
      );

      final useCase = ExportBackup(
        parkingRepository: parking,
        vehicleTypeRepository: FakeVehicleTypeRepository(types: const [car]),
        backupCodecs: codecs,
      );

      final result = await useCase(
        start: DateTime(2026, 6, 15),
        end: DateTime(2026, 6, 15, 23, 59, 59),
      );

      expect(result.valueOrNull, contains('DENTRO'));
      expect(result.valueOrNull, isNot(contains('ACTIVO')));
      expect(parking.getCompletedInRangeCalls, 1);
      expect(parking.getAllCalls, 0);
    });
  });

  group('ImportBackup', () {
    test('importa JSON reutilizando tipos y evitando duplicados', () async {
      final existingRecord = completedRecord(personName: 'Existente');

      final importedTypes = const [
        car,
        VehicleType(
          id: 9,
          name: 'Bus',
          pricingType: PricingType.perDay,
          price: 12000,
          isCustom: true,
        ),
      ];

      final importedRecords = [
        completedRecord(personName: 'Duplicado'),
        ParkingRecord(
          vehicleTypeId: 9,
          plate: 'BUS01',
          personName: 'Nuevo',
          checkIn: checkIn.add(const Duration(days: 1)),
        ),
      ];

      final json = const JsonBackupCodec().encode(
        records: importedRecords,
        types: importedTypes,
      );

      final parking = FakeParkingRepository(records: [existingRecord]);
      final types = FakeVehicleTypeRepository(types: const [car]);

      final useCase = ImportBackup(
        parkingRepository: parking,
        vehicleTypeRepository: types,
        backupCodecs: codecs,
      );

      final result = await useCase(json);

      expect(result.isSuccess, isTrue);
      expect(result.valueOrNull, 1);
      expect(parking.addAllCalls, 1);
      expect(parking.getRecordKeysCalls, 1);
      expect(types.getAllCalls, 1);
      expect(types.addAllCalls, 1);

      final bus = types.types.firstWhere((type) => type.name == 'Bus');
      expect(bus.id, isNotNull);
      expect(bus.isCustom, isTrue);

      final imported = parking.records
          .firstWhere((record) => record.personName == 'Nuevo');
      expect(imported.vehicleTypeId, bus.id);
      expect(parking.records, hasLength(2));
    });

    test('sigue importando respaldos CSV antiguos', () async {
      final csv = const CsvBackupCodec().encode(
        records: [completedRecord(plate: 'LEGACY', personName: 'Viejo')],
        types: const [car],
      );

      final parking = FakeParkingRepository();
      final types = FakeVehicleTypeRepository(types: const [car]);

      final useCase = ImportBackup(
        parkingRepository: parking,
        vehicleTypeRepository: types,
        backupCodecs: codecs,
      );

      final result = await useCase(csv);

      expect(result.isSuccess, isTrue);
      expect(result.valueOrNull, 1);
      expect(parking.records.single.plate, 'LEGACY');
    });

    test('devuelve cero si el contenido no tiene registros', () async {
      final parking = FakeParkingRepository();
      final types = FakeVehicleTypeRepository();

      final useCase = ImportBackup(
        parkingRepository: parking,
        vehicleTypeRepository: types,
        backupCodecs: codecs,
      );

      final result = await useCase('contenido,inválido\n');

      expect(result.isSuccess, isTrue);
      expect(result.valueOrNull, 0);
      expect(parking.addAllCalls, 0);
    });

    test('falla con un JSON mal formado sin tocar la base', () async {
      final parking = FakeParkingRepository();

      final useCase = ImportBackup(
        parkingRepository: parking,
        vehicleTypeRepository: FakeVehicleTypeRepository(),
        backupCodecs: codecs,
      );

      final result = await useCase('{ "records": [ ');

      expect(result.isFailure, isTrue);
      expect(result.errorOrNull, isA<BackupException>());
      expect(parking.addAllCalls, 0);
      expect(parking.getRecordKeysCalls, 0);
    });
  });
}
