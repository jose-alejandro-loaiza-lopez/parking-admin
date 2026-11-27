import 'dart:convert';

import '../../core/error/app_exception.dart';
import '../../domain/entities/parking_record.dart';
import '../../domain/entities/pricing_type.dart';
import '../../domain/entities/vehicle_type.dart';
import '../../domain/services/backup_codec.dart';

/// Codificador JSON de respaldos.
///
/// Ventajas frente al CSV: conserva los tipos nativos (números, booleanos y
/// nulos), no depende de delimitadores ni de escapes y permite versionar el
/// esquema con [schemaVersion].
class JsonBackupCodec implements BackupCodec {
  const JsonBackupCodec();

  /// Versión del esquema de respaldo.
  static const int schemaVersion = 2;

  /// Marca que identifica un archivo de respaldo de la aplicación.
  static const String formatMarker = 'parking_admin_backup';

  static const JsonEncoder _encoder = JsonEncoder.withIndent('  ');

  @override
  BackupFormat get format => BackupFormat.json;

  @override
  String encode({
    required List<ParkingRecord> records,
    required List<VehicleType> types,
  }) {
    return _encoder.convert({
      'format': formatMarker,
      'schemaVersion': schemaVersion,
      'exportedAt': DateTime.now().toIso8601String(),
      'vehicleTypes': [
        for (final type in types)
          {
            'id': type.id,
            'name': type.name,
            'pricingType': type.pricingType.dbValue,
            'price': type.price,
            'isCustom': type.isCustom,
            'isDefault': type.isDefault,
          },
      ],
      'records': [
        for (final record in records)
          {
            'vehicleTypeId': record.vehicleTypeId,
            'plate': record.plate,
            'personName': record.personName,
            'cedula': record.cedula,
            'checkIn': record.checkIn.toIso8601String(),
            'checkOut': record.checkOut?.toIso8601String(),
            'totalAmount': record.totalAmount,
            'isActive': record.isActive,
          },
      ],
    });
  }

  @override
  BackupPayload decode(String content) {
    final Object? decoded;
    try {
      decoded = jsonDecode(content.replaceFirst('\uFEFF', ''));
    } on FormatException {
      throw const BackupException('El archivo no contiene un JSON válido');
    }

    if (decoded is! Map<String, dynamic>) {
      throw const BackupException(
        'El respaldo no tiene la estructura esperada',
      );
    }

    final types = <VehicleType>[];
    final typeRows = decoded['vehicleTypes'];
    if (typeRows is List) {
      for (final row in typeRows) {
        final type = _parseType(row);
        if (type != null) types.add(type);
      }
    }

    final records = <ParkingRecord>[];
    final recordRows = decoded['records'];
    if (recordRows is List) {
      for (final row in recordRows) {
        final record = _parseRecord(row);
        if (record != null) records.add(record);
      }
    }

    return BackupPayload(types: types, records: records);
  }

  VehicleType? _parseType(Object? row) {
    if (row is! Map) return null;

    final name = _string(row['name'])?.trim();
    final price = _double(row['price']);
    if (name == null || name.isEmpty || price == null) return null;

    return VehicleType(
      id: _int(row['id']),
      name: name,
      pricingType: PricingType.fromDb(_string(row['pricingType'])),
      price: price,
      isCustom: _bool(row['isCustom']),
      isDefault: _bool(row['isDefault']),
    );
  }

  ParkingRecord? _parseRecord(Object? row) {
    if (row is! Map) return null;

    final vehicleTypeId = _int(row['vehicleTypeId']);
    final personName = _string(row['personName'])?.trim();
    final checkIn = _date(row['checkIn']);
    if (vehicleTypeId == null ||
        personName == null ||
        personName.isEmpty ||
        checkIn == null) {
      return null;
    }

    final checkOut = _date(row['checkOut']);

    return ParkingRecord(
      vehicleTypeId: vehicleTypeId,
      plate: _emptyToNull(_string(row['plate'])),
      personName: personName,
      cedula: _emptyToNull(_string(row['cedula'])),
      checkIn: checkIn,
      checkOut: checkOut,
      totalAmount: _double(row['totalAmount']),
      isActive: checkOut == null,
    );
  }

  static String? _string(Object? value) => value is String ? value : null;

  static bool _bool(Object? value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    return false;
  }

  static int? _int(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value.trim());
    return null;
  }

  static double? _double(Object? value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value.trim());
    return null;
  }

  static DateTime? _date(Object? value) {
    final raw = _string(value)?.trim();
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw);
  }

  static String? _emptyToNull(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}
