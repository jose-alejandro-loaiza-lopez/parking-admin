import 'package:material_ui/material_ui.dart';

import '../../core/di/app_scope.dart';
import '../../core/result/result.dart';
import '../../core/utils/formatters.dart';
import '../../domain/entities/pricing_type.dart';
import '../../domain/entities/vehicle_type.dart';
import '../controllers/vehicle_types_controller.dart';

/// Catálogo de tipos de vehículo y tarifas.
class VehicleTypesScreen extends StatefulWidget {
  const VehicleTypesScreen({super.key, this.controller});

  final VehicleTypesController? controller;

  @override
  State<VehicleTypesScreen> createState() => _VehicleTypesScreenState();
}

class _VehicleTypesScreenState extends State<VehicleTypesScreen> {
  VehicleTypesController? _controller;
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
      _controller = VehicleTypesController(
        getVehicleTypes: dependencies.getVehicleTypes,
        saveVehicleType: dependencies.saveVehicleType,
        deleteVehicleType: dependencies.deleteVehicleType,
      );
      _ownsController = true;
    }

    _controller!.load();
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
    VehicleTypesController controller,
  ) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tipos de vehículo'),
        surfaceTintColor: Colors.transparent,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addType(controller),
        child: const Icon(Icons.add),
      ),
      body: controller.isLoading && controller.types.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: controller.types.length,
              itemBuilder: (context, index) {
                final type = controller.types[index];
                return _buildTypeCard(context, controller, type);
              },
            ),
    );
  }

  Widget _buildTypeCard(
    BuildContext context,
    VehicleTypesController controller,
    VehicleType type,
  ) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          child: Text(type.name.substring(0, 1).toUpperCase()),
        ),
        title: Text(type.name),
        subtitle: Text(
          '${type.pricingLabel}: ${Formatters.currency(type.price)}',
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (type.isDefault)
              const Padding(
                padding: EdgeInsets.only(right: 4),
                child: Chip(
                  label: Text(
                    'Predefinido',
                    style: TextStyle(fontSize: 11),
                  ),
                  visualDensity: VisualDensity.compact,
                ),
              ),
            IconButton(
              icon: const Icon(Icons.edit, size: 20),
              onPressed: () => _editType(controller, type),
            ),
            IconButton(
              icon: const Icon(Icons.delete, size: 20, color: Colors.red),
              onPressed: () => _deleteType(controller, type),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _addType(VehicleTypesController controller) async {
    final result = await showDialog<VehicleType>(
      context: context,
      builder: (_) => const _VehicleTypeDialog(),
    );
    if (result == null || !mounted) return;
    await _save(controller, result);
  }

  Future<void> _editType(
    VehicleTypesController controller,
    VehicleType type,
  ) async {
    final result = await showDialog<VehicleType>(
      context: context,
      builder: (_) => _VehicleTypeDialog(type: type),
    );
    if (result == null || !mounted) return;
    await _save(controller, result);
  }

  Future<void> _save(
    VehicleTypesController controller,
    VehicleType type,
  ) async {
    final result = await controller.save(type);
    if (!mounted) return;

    switch (result) {
      case Success<VehicleType>():
        break;
      case Failure<VehicleType>(:final error):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.message)),
        );
    }
  }

  Future<void> _deleteType(
    VehicleTypesController controller,
    VehicleType type,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Eliminar tipo'),
        content: Text('¿Eliminar "${type.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'Eliminar',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;

    final result = await controller.delete(type);
    if (!mounted) return;

    switch (result) {
      case Success<void>():
        break;
      case Failure<void>(:final error):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.message)),
        );
    }
  }
}

class _VehicleTypeDialog extends StatefulWidget {
  const _VehicleTypeDialog({this.type});

  final VehicleType? type;

  @override
  State<_VehicleTypeDialog> createState() => _VehicleTypeDialogState();
}

class _VehicleTypeDialogState extends State<_VehicleTypeDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _priceController;
  late PricingType _pricingType;

  bool get _isEditing => widget.type != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.type?.name ?? '');
    _priceController = TextEditingController(
      text: widget.type?.price.toString() ?? '',
    );
    _pricingType = widget.type?.pricingType ?? PricingType.perHour;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_isEditing ? 'Editar tipo' : 'Agregar tipo'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Nombre',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value == null || value.trim().isEmpty ? 'Requerido' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<PricingType>(
                initialValue: _pricingType,
                decoration: const InputDecoration(
                  labelText: 'Tipo de tarifa',
                  border: OutlineInputBorder(),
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
                  if (value != null) {
                    setState(() => _pricingType = value);
                  }
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _priceController,
                decoration: const InputDecoration(
                  labelText: r'Precio ($)',
                  border: OutlineInputBorder(),
                  prefixText: r'$ ',
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Requerido';
                  }
                  final price = double.tryParse(value.trim());
                  if (price == null || price < 0) {
                    return 'Ingrese un valor válido';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(_isEditing ? 'Guardar' : 'Agregar'),
        ),
      ],
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    Navigator.pop(
      context,
      VehicleType(
        id: widget.type?.id,
        name: _nameController.text.trim(),
        pricingType: _pricingType,
        price: double.parse(_priceController.text.trim()),
        isCustom: widget.type?.isCustom ?? !_isEditing,
        isDefault: widget.type?.isDefault ?? false,
      ),
    );
  }
}
