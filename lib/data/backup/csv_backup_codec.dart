import 'package:csv/csv.dart';

import '../../domain/entities/parking_record.dart';
import '../../domain/entities/pricing_type.dart';
import '../../domain/entities/vehicle_type.dart';
import '../../domain/services/backup_codec.dart';

/// Codificador CSV compatible con los respaldos de versiones anteriores.
///
/// Formato:
/// ```
/// __TIPO__,id,name,pricing_type,price,is_custom,is_default
/// __REG__,vehicle_type_id,plate,person_name,cedula,check_in,check_out,total
/// ```
class CsvBackupCodec implements BackupCodec {
  const CsvBackupCodec();

  static final Csv _csv = Csv();

  static const String _typeMarker = '__TIPO__';
  static const String _recordMarker = '__REG__';

  @override
  BackupFormat get format => BackupFormat.csv;

  @override
  String encode({
    required List<ParkingRecord> records,
    required List<VehicleType> types,
  }) {
    final rows = <List<Object?>>[
      [
        _typeMarker,
        'id',
        'name',
        'pricing_type',
        'price',
        'is_custom',
        'is_default',
      ],
      for (final type in types)
        [
          _typeMarker,
          type.id,
          type.name,
          type.pricingType.dbValue,
          type.price,
          type.isCustom ? 1 : 0,
          type.isDefault ? 1 : 0,
        ],
      [
        _recordMarker,
        'vehicle_type_id',
        'plate',
        'person_name',
        'cedula',
        'check_in',
        'check_out',
        'total',
      ],
      for (final record in records)
        [
          _recordMarker,
          record.vehicleTypeId,
          record.plate ?? '',
          record.personName,
          record.cedula ?? '',
          record.checkIn.toIso8601String(),
          record.checkOut?.toIso8601String() ?? '',
          record.totalAmount ?? '',
        ],
    ];

    return _csv.encode(rows);
  }

  @override
  BackupPayload decode(String content) {
    final rows = _csv.decode(content);

    final types = <VehicleType>[];
    final records = <ParkingRecord>[];
    var readingRecords = false;

    for (final row in rows) {
      if (row.isEmpty) continue;
      final marker = row[0].toString();

      if (marker == _recordMarker) {
        readingRecords = true;
        if (_isRecordHeader(row)) continue;
        final record = _parseRecord(row);
        if (record != null) records.add(record);
      } else if (marker == _typeMarker && !readingRecords) {
        if (_isTypeHeader(row)) continue;
        final type = _parseType(row);
        if (type != null) types.add(type);
      }
    }

    return BackupPayload(types: types, records: records);
  }

  bool _isTypeHeader(List<Object?> row) =>
      row.length > 1 && row[1].toString() == 'id';

  bool _isRecordHeader(List<Object?> row) =>
      row.length > 1 && row[1].toString() == 'vehicle_type_id';

  VehicleType? _parseType(List<Object?> row) {
    if (row.length < 7) return null;

    final id = int.tryParse(row[1].toString());
    final name = row[2].toString().trim();
    final price = double.tryParse(row[4].toString());

    if (id == null || name.isEmpty || price == null) return null;

    return VehicleType(
      id: id,
      name: name,
      pricingType: PricingType.fromDb(row[3].toString()),
      price: price,
      isCustom: row[5].toString() == '1',
      isDefault: row[6].toString() == '1',
    );
  }

  ParkingRecord? _parseRecord(List<Object?> row) {
    if (row.length < 8) return null;

    final vehicleTypeId = int.tryParse(row[1].toString());
    final personName = row[3].toString().trim();
    final checkIn = DateTime.tryParse(row[5].toString());

    if (vehicleTypeId == null || personName.isEmpty || checkIn == null) {
      return null;
    }

    final plate = row[2].toString().trim();
    final cedula = row[4].toString().trim();
    final checkOutRaw = row[6].toString().trim();
    final checkOut = checkOutRaw.isEmpty
        ? null
        : DateTime.tryParse(checkOutRaw);
    final total = double.tryParse(row[7].toString());

    return ParkingRecord(
      vehicleTypeId: vehicleTypeId,
      plate: plate.isEmpty ? null : plate,
      personName: personName,
      cedula: cedula.isEmpty ? null : cedula,
      checkIn: checkIn,
      checkOut: checkOut,
      totalAmount: total,
      isActive: checkOut == null,
    );
  }
}
