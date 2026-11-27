import 'package:material_ui/material_ui.dart';

/// Tarjeta compacta con una métrica.
class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    this.large = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final bool large;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      margin: EdgeInsets.zero,
      child: Padding(
        padding: large
            ? const EdgeInsets.all(16)
            : const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        child: Column(
          children: [
            Icon(icon, color: color, size: large ? 32 : 24),
            SizedBox(height: large ? 8 : 4),
            Text(
              value,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: large ? 20 : 16,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              label,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
