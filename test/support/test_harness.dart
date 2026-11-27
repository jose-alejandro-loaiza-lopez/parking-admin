import 'package:parking_admin/core/di/app_dependencies.dart';
import 'package:parking_admin/data/backup/csv_backup_codec.dart';
import 'package:parking_admin/data/backup/json_backup_codec.dart';
import 'package:parking_admin/domain/entities/parking_record.dart';
import 'package:parking_admin/domain/entities/pricing_type.dart';
import 'package:parking_admin/domain/entities/vehicle_type.dart';
import 'package:parking_admin/domain/services/backup_codec.dart';

import '../fakes/fake_backup_file_repository.dart';
import '../fakes/fake_parking_repository.dart';
import '../fakes/fake_theme_repository.dart';
import '../fakes/fake_vehicle_type_repository.dart';

/// Agrupa los dobles y las dependencias ya cableadas para las pruebas.
class TestHarness {
  TestHarness({
    List<ParkingRecord> records = const [],
    List<VehicleType> types = const [],
    DateTime? now,
  })  : parking = FakeParkingRepository(records: records),
        vehicleTypes = FakeVehicleTypeRepository(types: types),
        theme = FakeThemeRepository(),
        backupFiles = FakeBackupFileRepository(),
        now = now ?? DateTime(2026, 6, 15, 10) {
    dependencies = AppDependencies(
      parkingRepository: parking,
      vehicleTypeRepository: vehicleTypes,
      themeRepository: theme,
      backupCodecs: BackupCodecRegistry([
        const JsonBackupCodec(),
        const CsvBackupCodec(),
      ]),
      backupFileRepository: backupFiles,
      clock: () => this.now,
    );
  }

  final FakeParkingRepository parking;
  final FakeVehicleTypeRepository vehicleTypes;
  final FakeThemeRepository theme;
  final FakeBackupFileRepository backupFiles;
  final DateTime now;

  late final AppDependencies dependencies;

  static const VehicleType car = VehicleType(
    id: 1,
    name: 'Carro',
    pricingType: PricingType.perHour,
    price: 5000,
    isDefault: true,
  );

  static const VehicleType motorcycle = VehicleType(
    id: 2,
    name: 'Moto',
    pricingType: PricingType.perHour,
    price: 3000,
    isDefault: true,
  );

  static const VehicleType bicycle = VehicleType(
    id: 3,
    name: 'Bicicleta',
    pricingType: PricingType.flatRate,
    price: 2000,
    isDefault: true,
  );

  static const List<VehicleType> defaultTypes = [car, motorcycle, bicycle];
}
