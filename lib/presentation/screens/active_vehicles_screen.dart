import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/di/app_scope.dart';
import '../../core/utils/formatters.dart';
import '../../domain/entities/parking_record.dart';
import '../controllers/active_vehicles_controller.dart';
import '../widgets/active_vehicle_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_state.dart';
import '../widgets/search_field.dart';
import '../widgets/stat_card.dart';
import 'check_in_screen.dart';
import 'check_out_screen.dart';

/// Pantalla principal: métricas del día y vehículos estacionados.
class ActiveVehiclesScreen extends StatefulWidget {
  const ActiveVehiclesScreen({
    super.key,
    this.showFab = true,
    this.controller,
  });

  final bool showFab;
  final ActiveVehiclesController? controller;

  @override
  State<ActiveVehiclesScreen> createState() => _ActiveVehiclesScreenState();
}

class _ActiveVehiclesScreenState extends State<ActiveVehiclesScreen> {
  final TextEditingController _searchController = TextEditingController();

  ActiveVehiclesController? _controller;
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
      _controller = ActiveVehiclesController(
        getDashboard: dependencies.getDashboard,
      );
      _ownsController = true;
    }

    _controller!.load();
  }

  @override
  void dispose() {
    _searchController.dispose();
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
    ActiveVehiclesController controller,
  ) {
    final data = controller.data;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.appName),
        centerTitle: true,
        surfaceTintColor: Colors.transparent,
      ),
      body: _buildBody(context, controller, data.today.completedCount),
      floatingActionButton: widget.showFab
          ? FloatingActionButton.extended(
              onPressed: () => _openCheckIn(context),
              icon: const Icon(Icons.add),
              label: const Text('Registrar ingreso'),
            )
          : null,
    );
  }

  Widget _buildBody(
    BuildContext context,
    ActiveVehiclesController controller,
    int completedToday,
  ) {
    final data = controller.data;

    if (controller.isLoading && data.activeRecords.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (controller.errorMessage != null && data.activeRecords.isEmpty) {
      return ErrorState(
        message: controller.errorMessage!,
        onRetry: controller.load,
      );
    }

    return RefreshIndicator(
      onRefresh: controller.load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(8),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Expanded(
                  child: StatCard(
                    icon: Icons.directions_car,
                    label: 'Activos',
                    value: '${data.activeCount}',
                    color: Colors.blue,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: StatCard(
                    icon: Icons.check_circle,
                    label: 'Completados hoy',
                    value: '$completedToday',
                    color: Colors.green,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: StatCard(
                    icon: Icons.attach_money,
                    label: 'Ingreso hoy',
                    value: Formatters.currency(data.today.totalIncome),
                    color: Colors.orange,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          SearchField(
            controller: _searchController,
            query: controller.query,
            onChanged: controller.search,
            hintText: 'Buscar por placa, nombre o cédula...',
          ),
          const SizedBox(height: 4),
          if (controller.visibleRecords.isEmpty)
            EmptyState(
              icon: Icons.directions_car,
              message: controller.isSearching
                  ? 'No hay coincidencias para la búsqueda'
                  : 'No hay vehículos estacionados',
            )
          else
            ...controller.visibleRecords.map(
              (record) => ActiveVehicleCard(
                record: record,
                typeName: data.typeNameFor(record),
                onTap: () => _openCheckOut(context, record),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _openCheckIn(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const CheckInScreen()),
    );
    if (!mounted) return;
    _controller?.load();
  }

  Future<void> _openCheckOut(
    BuildContext context,
    ParkingRecord record,
  ) async {
    final controller = _controller;
    if (controller == null) return;

    final vehicleType = controller.data.vehicleTypesById[record.vehicleTypeId];
    if (vehicleType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se encontró el tipo de vehículo del registro'),
        ),
      );
      return;
    }

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CheckOutScreen(
          record: record,
          vehicleType: vehicleType,
        ),
      ),
    );
    if (!mounted) return;
    controller.load();
  }
}
