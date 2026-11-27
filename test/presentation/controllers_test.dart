import 'package:flutter_test/flutter_test.dart';
import 'package:parking_admin/data/backup/csv_backup_codec.dart';
import 'package:parking_admin/domain/entities/app_theme_mode.dart';
import 'package:parking_admin/domain/entities/parking_record.dart';
import 'package:parking_admin/domain/entities/pricing_type.dart';
import 'package:parking_admin/domain/entities/vehicle_type.dart';
import 'package:parking_admin/domain/services/backup_codec.dart';
import 'package:parking_admin/domain/usecases/get_dashboard.dart';
import 'package:parking_admin/presentation/controllers/active_vehicles_controller.dart';
import 'package:parking_admin/presentation/controllers/check_in_controller.dart';
import 'package:parking_admin/presentation/controllers/history_controller.dart';
import 'package:parking_admin/presentation/controllers/settings_controller.dart';
import 'package:parking_admin/presentation/controllers/theme_controller.dart';
import 'package:parking_admin/presentation/controllers/vehicle_types_controller.dart';

import '../fakes/fake_parking_repository.dart';
import '../fakes/fake_vehicle_type_repository.dart';
import '../support/test_harness.dart';

void main() {
  final now = DateTime(2026, 6, 15, 10);

  ParkingRecord activeRecord({String plate = 'ABC123'}) => ParkingRecord(
        id: 1,
        vehicleTypeId: 1,
        plate: plate,
        personName: 'Ana',
        checkIn: now.subtract(const Duration(hours: 1)),
      );

  group('ActiveVehiclesController', () {
    test('carga el panel y filtra en memoria sin consultar de nuevo', () async {
      final harness = TestHarness(
        records: [activeRecord()],
        types: TestHarness.defaultTypes,
        now: now,
      );
      final controller = ActiveVehiclesController(
        getDashboard: harness.dependencies.getDashboard,
      );

      await controller.load();

      expect(controller.isLoading, isFalse);
      expect(controller.errorMessage, isNull);
      expect(controller.data.activeCount, 1);
      expect(controller.visibleRecords, hasLength(1));

      controller.search('abc');
      expect(controller.visibleRecords, hasLength(1));
      expect(controller.isSearching, isTrue);

      controller.search('zzz');
      expect(controller.visibleRecords, isEmpty);
      expect(harness.parking.getActiveCalls, 1);
    });

    test('expone un mensaje de error si falla la lectura', () async {
      final parking = FakeParkingRepository(failReads: true);
      final controller = ActiveVehiclesController(
        getDashboard: GetDashboard(
          parkingRepository: parking,
          vehicleTypeRepository: FakeVehicleTypeRepository(),
          clock: () => now,
        ),
      );

      await controller.load();

      expect(controller.isLoading, isFalse);
      expect(controller.errorMessage, isNotNull);
    });
  });

  group('CheckInController', () {
    late TestHarness harness;
    late CheckInController controller;

    setUp(() {
      harness = TestHarness(
        types: TestHarness.defaultTypes,
        now: now,
      );
      controller = CheckInController(
        getVehicleTypes: harness.dependencies.getVehicleTypes,
        registerCheckIn: harness.dependencies.registerCheckIn,
        vehicleTypeGuesser: harness.dependencies.vehicleTypeGuesser,
      );
    });

    test('selecciona bicicleta por defecto y autodetecta según la placa',
        () async {
      await controller.loadTypes();

      expect(controller.selectedTypeId, 3);

      controller.onPlateChanged('ABC123');
      expect(controller.selectedTypeId, 1);

      controller.onPlateChanged('ABC12A');
      expect(controller.selectedTypeId, 2);
    });

    test('respeta la selección manual del usuario', () async {
      await controller.loadTypes();

      controller.selectType(TestHarness.bicycle);
      controller.onPlateChanged('ABC123');

      expect(controller.selectedTypeId, 3);
    });

    test('permite registrar con un tipo creado al vuelo', () async {
      await controller.loadTypes();

      controller.selectCustomType();
      controller.setCustomPricingType(PricingType.flatRate);

      expect(controller.isCustomType, isTrue);
      expect(controller.selectedTypeId, isNull);

      final result = await controller.submit(
        plate: 'BUS01',
        personName: 'Empresa',
        customName: 'Bus',
        customPrice: '12000',
      );

      expect(result.isSuccess, isTrue);
      expect(
        harness.vehicleTypes.types.any((type) => type.name == 'Bus'),
        isTrue,
      );
      expect(harness.parking.records.single.vehicleTypeId,
          isNot(equals(1)));
    });

    test('registra con un tipo existente', () async {
      await controller.loadTypes();

      final result = await controller.submit(
        plate: 'abc123',
        personName: 'Ana',
      );

      expect(result.isSuccess, isTrue);
      expect(harness.parking.records.single.plate, 'ABC123');
      expect(harness.parking.records.single.vehicleTypeId, 3);
    });
  });

  group('HistoryController', () {
    test('filtra y elimina registros recargando la lista', () async {
      final harness = TestHarness(
        records: [
          ParkingRecord(
            id: 1,
            vehicleTypeId: 1,
            plate: 'ABC123',
            personName: 'Ana',
            checkIn: now,
          ),
          ParkingRecord(
            id: 2,
            vehicleTypeId: 1,
            plate: 'XYZ999',
            personName: 'Luis',
            checkIn: now,
          ),
        ],
        types: TestHarness.defaultTypes,
        now: now,
      );
      final controller = HistoryController(
        getHistory: harness.dependencies.getHistory,
        deleteParkingRecord: harness.dependencies.deleteParkingRecord,
        initialDate: now,
      );

      await controller.load();
      expect(controller.visibleRecords, hasLength(2));

      controller.search('ana');
      expect(controller.visibleRecords, hasLength(1));

      final result = await controller.delete(controller.visibleRecords.single);

      expect(result.isSuccess, isTrue);
      expect(harness.parking.deleteCalls, 1);
      expect(harness.parking.records, hasLength(1));
      expect(harness.parking.getByDateRangeCalls, 2);
    });
  });

  group('VehicleTypesController', () {
    test('crea, actualiza y elimina tipos', () async {
      final harness = TestHarness(types: TestHarness.defaultTypes, now: now);
      final controller = VehicleTypesController(
        getVehicleTypes: harness.dependencies.getVehicleTypes,
        saveVehicleType: harness.dependencies.saveVehicleType,
        deleteVehicleType: harness.dependencies.deleteVehicleType,
      );

      await controller.load();
      expect(controller.types, hasLength(3));

      final created = await controller.save(
        const VehicleType(
          name: '  Bus  ',
          pricingType: PricingType.perDay,
          price: 12000,
        ),
      );
      expect(created.isSuccess, isTrue);
      expect(created.valueOrNull?.name, 'Bus');
      expect(controller.types, hasLength(4));

      final deleted = await controller.delete(created.valueOrNull!);
      expect(deleted.isSuccess, isTrue);
      expect(controller.types, hasLength(3));
    });

    test('rechaza tipos sin nombre', () async {
      final harness = TestHarness(types: TestHarness.defaultTypes, now: now);
      final controller = VehicleTypesController(
        getVehicleTypes: harness.dependencies.getVehicleTypes,
        saveVehicleType: harness.dependencies.saveVehicleType,
        deleteVehicleType: harness.dependencies.deleteVehicleType,
      );

      final result = await controller.save(
        const VehicleType(
          name: ' ',
          pricingType: PricingType.perHour,
          price: 1000,
        ),
      );

      expect(result.isFailure, isTrue);
      expect(harness.vehicleTypes.addCalls, 0);
    });
  });

  group('SettingsController', () {
    test('exporta y comparte el archivo en JSON por defecto', () async {
      final harness = TestHarness(
        records: [
          ParkingRecord(
            id: 1,
            vehicleTypeId: 1,
            personName: 'Ana',
            checkIn: now,
            checkOut: now.add(const Duration(hours: 1)),
            totalAmount: 5000,
            isActive: false,
          ),
        ],
        types: TestHarness.defaultTypes,
        now: now,
      );
      final controller = SettingsController(
        exportBackup: harness.dependencies.exportBackup,
        importBackup: harness.dependencies.importBackup,
        clearParkingRecords: harness.dependencies.clearParkingRecords,
        backupFileRepository: harness.backupFiles,
      );

      final result = await controller.exportBackup();

      expect(result.isSuccess, isTrue);
      expect(harness.backupFiles.shareCalls, 1);
      expect(harness.backupFiles.sharedContent, contains('"records"'));
      expect(harness.backupFiles.sharedFileName, endsWith('.json'));
    });

    test('exporta en CSV cuando se solicita', () async {
      final harness = TestHarness(
        records: [
          ParkingRecord(
            id: 1,
            vehicleTypeId: 1,
            personName: 'Ana',
            checkIn: now,
            checkOut: now.add(const Duration(hours: 1)),
            totalAmount: 5000,
            isActive: false,
          ),
        ],
        types: TestHarness.defaultTypes,
        now: now,
      );
      final controller = SettingsController(
        exportBackup: harness.dependencies.exportBackup,
        importBackup: harness.dependencies.importBackup,
        clearParkingRecords: harness.dependencies.clearParkingRecords,
        backupFileRepository: harness.backupFiles,
      );

      final result = await controller.exportBackup(
        format: BackupFormat.csv,
      );

      expect(result.isSuccess, isTrue);
      expect(harness.backupFiles.sharedContent, contains('__REG__'));
      expect(harness.backupFiles.sharedFileName, endsWith('.csv'));
    });

    test('importa el CSV elegido y devuelve el conteo', () async {
      final harness = TestHarness(
        types: TestHarness.defaultTypes,
        now: now,
      );
      final csv = const CsvBackupCodec().encode(
        records: [
          ParkingRecord(
            vehicleTypeId: 1,
            plate: 'ABC123',
            personName: 'Ana',
            checkIn: now,
          ),
        ],
        types: TestHarness.defaultTypes,
      );
      harness.backupFiles.contentToPick = csv;

      final controller = SettingsController(
        exportBackup: harness.dependencies.exportBackup,
        importBackup: harness.dependencies.importBackup,
        clearParkingRecords: harness.dependencies.clearParkingRecords,
        backupFileRepository: harness.backupFiles,
      );

      final result = await controller.importBackup();

      expect(result?.isSuccess, isTrue);
      expect(result?.valueOrNull, 1);
      expect(harness.parking.addAllCalls, 1);
    });

    test('devuelve null si el usuario cancela la selección', () async {
      final harness = TestHarness(types: TestHarness.defaultTypes, now: now);
      final controller = SettingsController(
        exportBackup: harness.dependencies.exportBackup,
        importBackup: harness.dependencies.importBackup,
        clearParkingRecords: harness.dependencies.clearParkingRecords,
        backupFileRepository: harness.backupFiles,
      );

      final result = await controller.importBackup();

      expect(result, isNull);
      expect(harness.backupFiles.pickCalls, 1);
    });

    test('borra todos los registros', () async {
      final harness = TestHarness(
        records: [activeRecord()],
        types: TestHarness.defaultTypes,
        now: now,
      );
      final controller = SettingsController(
        exportBackup: harness.dependencies.exportBackup,
        importBackup: harness.dependencies.importBackup,
        clearParkingRecords: harness.dependencies.clearParkingRecords,
        backupFileRepository: harness.backupFiles,
      );

      final result = await controller.clearAllRecords();

      expect(result.isSuccess, isTrue);
      expect(harness.parking.records, isEmpty);
      expect(harness.parking.clearAllCalls, 1);
    });
  });

  group('ThemeController', () {
    test('carga y persiste el tema', () async {
      final harness = TestHarness(now: now);
      harness.theme.mode = AppThemeMode.dark;
      final controller = ThemeController(harness.theme);

      await controller.initialize();
      expect(controller.mode, AppThemeMode.dark);

      await controller.setMode(AppThemeMode.light);
      expect(controller.mode, AppThemeMode.light);
      expect(harness.theme.mode, AppThemeMode.light);
      expect(harness.theme.saveCalls, 1);
    });
  });
}
