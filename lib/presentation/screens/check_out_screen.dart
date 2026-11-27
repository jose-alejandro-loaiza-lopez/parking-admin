import 'package:material_ui/material_ui.dart';

import '../../core/di/app_scope.dart';
import '../../core/result/result.dart';
import '../../core/utils/formatters.dart';
import '../../domain/entities/parking_record.dart';
import '../../domain/entities/vehicle_type.dart';
import '../../domain/usecases/process_check_out.dart';
import '../controllers/check_out_controller.dart';
import '../widgets/elapsed_time_text.dart';

/// Pantalla para procesar la salida y cobrar.
class CheckOutScreen extends StatefulWidget {
  const CheckOutScreen({
    super.key,
    required this.record,
    required this.vehicleType,
    this.controller,
  });

  final ParkingRecord record;
  final VehicleType vehicleType;
  final CheckOutController? controller;

  @override
  State<CheckOutScreen> createState() => _CheckOutScreenState();
}

class _CheckOutScreenState extends State<CheckOutScreen> {
  CheckOutController? _controller;
  bool _ownsController = false;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;

    final injected = widget.controller;
    if (injected != null) {
      _controller = injected;
    } else {
      final dependencies = AppScope.of(context);
      _controller = CheckOutController(
        processCheckOut: dependencies.processCheckOut,
        pricingService: dependencies.pricingService,
        record: widget.record,
        vehicleType: widget.vehicleType,
      );
      _ownsController = true;
    }
  }

  @override
  void dispose() {
    if (_ownsController) _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (controller == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => _buildScaffold(context, controller),
    );
  }

  Widget _buildScaffold(
    BuildContext context,
    CheckOutController controller,
  ) {
    final record = controller.record;
    final vehicleType = controller.vehicleType;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Procesar salida'),
        surfaceTintColor: Colors.transparent,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _InfoRow(label: 'Placa', value: record.plate ?? 'Sin placa'),
                  const Divider(),
                  _InfoRow(label: 'Persona', value: record.personName),
                  if (record.cedula != null) ...[
                    const Divider(),
                    _InfoRow(label: 'Cédula', value: record.cedula!),
                  ],
                  const Divider(),
                  _InfoRow(label: 'Tipo', value: vehicleType.name),
                  const Divider(),
                  _InfoRow(
                    label: 'Ingreso',
                    value: Formatters.dateTime(record.checkIn),
                  ),
                  const Divider(),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Tiempo transcurrido',
                          style: TextStyle(color: Colors.grey),
                        ),
                        ElapsedTimeText(
                          checkIn: record.checkIn,
                          style: const TextStyle(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(),
                  _InfoRow(
                    label: 'Tarifa aplicada',
                    value: '${vehicleType.pricingLabel}: '
                        '${Formatters.currency(vehicleType.price)}',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Column(
                  children: [
                    Text(
                      'Total a pagar',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      Formatters.currency(controller.amount),
                      style:
                          Theme.of(context).textTheme.headlineLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: controller.isSubmitting
                ? null
                : () => _confirm(controller),
            icon: controller.isSubmitting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.check),
            label: Text(
              controller.isSubmitting
                  ? 'Procesando...'
                  : 'Confirmar salida y cobrar',
            ),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirm(CheckOutController controller) async {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    final result = await controller.confirm();
    if (!mounted) return;

    switch (result) {
      case Success<CheckOutResult>(:final value):
        navigator.pop();
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              'Vehículo retirado. Total: '
              '${Formatters.currency(value.amount)}',
            ),
          ),
        );
      case Failure<CheckOutResult>(:final error):
        messenger.showSnackBar(SnackBar(content: Text(error.message)));
    }
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
