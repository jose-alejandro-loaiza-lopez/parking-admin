import '../../core/error/app_exception.dart';
import '../entities/parking_record.dart';
import '../entities/vehicle_type.dart';

/// Formatos de archivo de respaldo soportados.
enum BackupFormat {
  json('json', 'JSON'),
  csv('csv', 'CSV');

  const BackupFormat(this.extension, this.label);

  /// Extensión del archivo (sin punto).
  final String extension;

  /// Nombre para mostrar en la interfaz.
  final String label;
}

/// Formato serializado de un respaldo.
class BackupPayload {
  const BackupPayload({required this.types, required this.records});

  final List<VehicleType> types;
  final List<ParkingRecord> records;
}

/// Contrato de codificación/decodificación de respaldos.
///
/// Patrón Adapter: el dominio define el formato lógico y la capa de datos lo
/// materializa en JSON o CSV sin que los casos de uso cambien.
abstract interface class BackupCodec {
  BackupFormat get format;

  String encode({
    required List<ParkingRecord> records,
    required List<VehicleType> types,
  });

  BackupPayload decode(String content);
}

/// Registro de codecs disponibles.
///
/// Patrón Registry: resuelve el codec por formato al exportar y detecta el
/// formato del contenido al importar. Los archivos que no son JSON se tratan
/// como CSV para seguir leyendo respaldos de versiones anteriores.
class BackupCodecRegistry {
  BackupCodecRegistry(List<BackupCodec> codecs)
      : _codecs = {for (final codec in codecs) codec.format: codec};

  final Map<BackupFormat, BackupCodec> _codecs;

  BackupCodec forFormat(BackupFormat format) {
    final codec = _codecs[format];
    if (codec == null) {
      throw const BackupException('Formato de respaldo no soportado');
    }
    return codec;
  }

  BackupCodec detect(String content) {
    final trimmed = content.replaceFirst('\uFEFF', '').trimLeft();
    return trimmed.startsWith('{')
        ? forFormat(BackupFormat.json)
        : forFormat(BackupFormat.csv);
  }
}
