import '../../core/utils/clock.dart';
import '../../data/backup/csv_backup_codec.dart';
import '../../data/backup/json_backup_codec.dart';
import '../../data/local/app_database.dart';
import '../../data/local/parking_record_dao.dart';
import '../../data/local/vehicle_type_dao.dart';
import '../../data/repositories/backup_file_repository_impl.dart';
import '../../data/repositories/cached_vehicle_type_repository.dart';
import '../../data/repositories/parking_repository_impl.dart';
import '../../data/repositories/theme_repository_impl.dart';
import '../../data/repositories/vehicle_type_repository_impl.dart';
import '../../domain/repositories/backup_file_repository.dart';
import '../../domain/repositories/parking_repository.dart';
import '../../domain/repositories/theme_repository.dart';
import '../../domain/repositories/vehicle_type_repository.dart';
import '../../domain/services/backup_codec.dart';
import '../../domain/services/pricing_strategy.dart';
import '../../domain/services/vehicle_type_guesser.dart';
import '../../domain/usecases/clear_parking_records.dart';
import '../../domain/usecases/delete_parking_record.dart';
import '../../domain/usecases/delete_vehicle_type.dart';
import '../../domain/usecases/export_backup.dart';
import '../../domain/usecases/get_dashboard.dart';
import '../../domain/usecases/get_history.dart';
import '../../domain/usecases/get_report.dart';
import '../../domain/usecases/get_vehicle_types.dart';
import '../../domain/usecases/import_backup.dart';
import '../../domain/usecases/process_check_out.dart';
import '../../domain/usecases/register_check_in.dart';
import '../../domain/usecases/save_vehicle_type.dart';

/// Composition root de la aplicación.
///
/// Aquí se decide qué implementaciones concretas se usan. Las pantallas y los
/// controladores solo conocen los contratos de dominio, lo que permite
/// sustituirlos por dobles en las pruebas.
class AppDependencies {
  AppDependencies({
    required this.parkingRepository,
    required this.vehicleTypeRepository,
    required this.themeRepository,
    required this.backupCodecs,
    required this.backupFileRepository,
    Clock clock = systemClock,
  }) : _clock = clock;

  factory AppDependencies.production() {
    final database = AppDatabase.instance;

    return AppDependencies(
      parkingRepository: ParkingRepositoryImpl(
        ParkingRecordDao(database),
      ),
      vehicleTypeRepository: CachedVehicleTypeRepository(
        VehicleTypeRepositoryImpl(VehicleTypeDao(database)),
      ),
      themeRepository: ThemeRepositoryImpl(),
      backupCodecs: BackupCodecRegistry([
        const JsonBackupCodec(),
        const CsvBackupCodec(),
      ]),
      backupFileRepository: BackupFileRepositoryImpl(),
    );
  }

  final ParkingRepository parkingRepository;
  final VehicleTypeRepository vehicleTypeRepository;
  final ThemeRepository themeRepository;
  final BackupCodecRegistry backupCodecs;
  final BackupFileRepository backupFileRepository;

  final Clock _clock;

  late final PricingService pricingService = PricingService();
  late final VehicleTypeGuesser vehicleTypeGuesser = const VehicleTypeGuesser();

  late final GetDashboard getDashboard = GetDashboard(
    parkingRepository: parkingRepository,
    vehicleTypeRepository: vehicleTypeRepository,
    clock: _clock,
  );

  late final GetHistory getHistory = GetHistory(
    parkingRepository: parkingRepository,
    vehicleTypeRepository: vehicleTypeRepository,
  );

  late final GetReport getReport = GetReport(
    parkingRepository: parkingRepository,
  );

  late final GetVehicleTypes getVehicleTypes = GetVehicleTypes(
    vehicleTypeRepository: vehicleTypeRepository,
  );

  late final RegisterCheckIn registerCheckIn = RegisterCheckIn(
    parkingRepository: parkingRepository,
    vehicleTypeRepository: vehicleTypeRepository,
    clock: _clock,
  );

  late final ProcessCheckOut processCheckOut = ProcessCheckOut(
    parkingRepository: parkingRepository,
    pricingService: pricingService,
    clock: _clock,
  );

  late final DeleteParkingRecord deleteParkingRecord = DeleteParkingRecord(
    parkingRepository: parkingRepository,
  );

  late final ClearParkingRecords clearParkingRecords = ClearParkingRecords(
    parkingRepository: parkingRepository,
  );

  late final SaveVehicleType saveVehicleType = SaveVehicleType(
    vehicleTypeRepository: vehicleTypeRepository,
  );

  late final DeleteVehicleType deleteVehicleType = DeleteVehicleType(
    vehicleTypeRepository: vehicleTypeRepository,
  );

  late final ExportBackup exportBackup = ExportBackup(
    parkingRepository: parkingRepository,
    vehicleTypeRepository: vehicleTypeRepository,
    backupCodecs: backupCodecs,
  );

  late final ImportBackup importBackup = ImportBackup(
    parkingRepository: parkingRepository,
    vehicleTypeRepository: vehicleTypeRepository,
    backupCodecs: backupCodecs,
  );
}
