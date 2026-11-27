import 'package:material_ui/material_ui.dart';

import '../../domain/entities/parking_record.dart';
import 'elapsed_time_text.dart';

/// Tarjeta de un vehículo actualmente estacionado.
class ActiveVehicleCard extends StatelessWidget {
  const ActiveVehicleCard({
    super.key,
    required this.record,
    required this.typeName,
    required this.onTap,
  });

  final ParkingRecord record;
  final String typeName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        title: Text(
          record.plate ?? 'Sin placa',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(record.personName),
            const SizedBox(height: 4),
            Row(
              children: [
                Text('$typeName · '),
                ElapsedTimeText(
                  checkIn: record.checkIn,
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    color: Colors.blue,
                  ),
                  showIcon: true,
                ),
              ],
            ),
          ],
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
