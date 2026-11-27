import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/formatters.dart';
import '../../domain/entities/parking_record.dart';

/// Factura de un registro de parqueo.
class InvoiceScreen extends StatelessWidget {
  const InvoiceScreen({
    super.key,
    required this.record,
    required this.typeName,
  });

  final ParkingRecord record;
  final String typeName;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(surfaceTintColor: Colors.transparent),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            'Factura',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            AppConstants.appName,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey,
                ),
          ),
          const Divider(height: 32),
          Text(
            typeName,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _row('Vehículo', record.plate ?? 'Sin placa'),
          _row('Conductor', record.personName),
          if (record.cedula != null) _row('Cédula', record.cedula!),
          _row('Ingreso', Formatters.dateTime(record.checkIn)),
          if (record.checkOut != null)
            _row('Salida', Formatters.dateTime(record.checkOut!)),
          _row('Tiempo', Formatters.duration(record.duration)),
          if (record.checkOut != null) ...[
            const Divider(height: 24),
            if (record.totalAmount != null)
              _row(
                'Total',
                Formatters.currency(record.totalAmount!),
                valueStyle: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _row(String label, String value, {TextStyle? valueStyle}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '$label:',
            style: const TextStyle(color: Colors.grey, fontSize: 16),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: valueStyle ?? const TextStyle(fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }
}
