import 'package:material_ui/material_ui.dart';

import '../../core/di/app_scope.dart';
import '../../core/result/result.dart';
import '../../domain/entities/parking_record.dart';
import '../../domain/entities/pricing_type.dart';
import '../controllers/check_in_controller.dart';

/// Formulario para registrar el ingreso de un vehículo.
class CheckInScreen extends StatefulWidget {
  const CheckInScreen({super.key, this.controller});

  final CheckInController? controller;

  @override
  State<CheckInScreen> createState() => _CheckInScreenState();
}

class _CheckInScreenState extends State<CheckInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _plateController = TextEditingController();
  final _nameController = TextEditingController();
  final _cedulaController = TextEditingController();
  final _customTypeController = TextEditingController();
  final _customPriceController = TextEditingController();

  CheckInController? _controller;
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
      _controller = CheckInController(
        getVehicleTypes: dependencies.getVehicleTypes,
        registerCheckIn: dependencies.registerCheckIn,
        vehicleTypeGuesser: dependencies.vehicleTypeGuesser,
      );
      _ownsController = true;
    }

    _controller!.loadTypes();
  }

  @override
  void dispose() {
    _plateController.dispose();
    _nameController.dispose();
    _cedulaController.dispose();
    _customTypeController.dispose();
    _customPriceController.dispose();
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
    CheckInController controller,
  ) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registrar ingreso'),
        surfaceTintColor: Colors.transparent,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildTypeSelector(context, controller),
            const SizedBox(height: 16),
            TextFormField(
              controller: _plateController,
              onChanged: controller.onPlateChanged,
              decoration: const InputDecoration(
                labelText: 'Placa (opcional)',
                hintText: 'ABC123',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.directions_car),
              ),
              textCapitalization: TextCapitalization.characters,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Nombre de la persona',
                hintText: 'Nombre completo',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
              validator: (value) =>
                  value == null || value.trim().isEmpty
                      ? 'Ingrese el nombre'
                      : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _cedulaController,
              decoration: const InputDecoration(
                labelText: 'Cédula (opcional)',
                hintText: 'Número de documento',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.badge),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: controller.isSubmitting
                  ? null
                  : () => _submit(controller),
              icon: controller.isSubmitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save),
              label: Text(
                controller.isSubmitting ? 'Guardando...' : 'Registrar ingreso',
              ),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeSelector(
    BuildContext context,
    CheckInController controller,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Tipo de vehículo',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 8),
        if (controller.errorMessage != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              controller.errorMessage!,
              style: const TextStyle(color: Colors.redAccent),
            ),
          ),
        if (controller.isLoading && controller.types.isEmpty)
          const LinearProgressIndicator()
        else if (controller.types.isNotEmpty)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ...controller.types.map(
                (type) => ChoiceChip(
                  label: Text(type.name),
                  selected: !controller.isCustomType &&
                      controller.selectedTypeId == type.id,
                  onSelected: (_) => controller.selectType(type),
                ),
              ),
              ChoiceChip(
                label: const Text('Otro...'),
                selected: controller.isCustomType,
                onSelected: (_) => controller.selectCustomType(),
              ),
            ],
          ),
        if (controller.isCustomType) ...[
          const SizedBox(height: 8),
          TextFormField(
            controller: _customTypeController,
            decoration: const InputDecoration(
              labelText: 'Nombre del tipo',
              hintText: 'Ej: Bus, Camión',
              border: OutlineInputBorder(),
            ),
            validator: (value) {
              if (!controller.isCustomType) return null;
              return value == null || value.trim().isEmpty
                  ? 'Ingrese el nombre del tipo'
                  : null;
            },
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<PricingType>(
            initialValue: controller.customPricingType,
            decoration: const InputDecoration(
              labelText: 'Tipo de tarifa',
              border: OutlineInputBorder(),
              isDense: true,
            ),
            items: const [
              DropdownMenuItem(
                value: PricingType.perHour,
                child: Text('Por hora'),
              ),
              DropdownMenuItem(
                value: PricingType.perMinute,
                child: Text('Por minuto'),
              ),
              DropdownMenuItem(
                value: PricingType.perDay,
                child: Text('Por día'),
              ),
              DropdownMenuItem(
                value: PricingType.flatRate,
                child: Text('Tarifa única'),
              ),
            ],
            onChanged: (value) {
              if (value != null) controller.setCustomPricingType(value);
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _customPriceController,
            decoration: const InputDecoration(
              labelText: 'Precio',
              hintText: '0',
              border: OutlineInputBorder(),
              prefixText: r'$ ',
              prefixIcon: Icon(Icons.attach_money),
            ),
            keyboardType: TextInputType.number,
            validator: (value) {
              if (!controller.isCustomType) return null;
              if (value == null || value.trim().isEmpty) {
                return 'Ingrese el precio';
              }
              final price = double.tryParse(value.trim());
              if (price == null || price < 0) return 'Precio inválido';
              return null;
            },
          ),
        ],
      ],
    );
  }

  Future<void> _submit(CheckInController controller) async {
    if (!_formKey.currentState!.validate()) return;

    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    final result = await controller.submit(
      plate: _plateController.text,
      personName: _nameController.text,
      cedula: _cedulaController.text,
      customName: _customTypeController.text,
      customPrice: _customPriceController.text,
    );

    if (!mounted) return;

    switch (result) {
      case Success<ParkingRecord>():
        navigator.pop();
        messenger.showSnackBar(
          const SnackBar(content: Text('Vehículo registrado correctamente')),
        );
      case Failure<ParkingRecord>(:final error):
        messenger.showSnackBar(SnackBar(content: Text(error.message)));
    }
  }
}
