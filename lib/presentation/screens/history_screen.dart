import 'package:material_ui/material_ui.dart';

import '../../core/di/app_scope.dart';
import '../../core/result/result.dart';
import '../../core/utils/formatters.dart';
import '../../domain/entities/parking_record.dart';
import '../controllers/history_controller.dart';
import '../widgets/date_range_selector.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_state.dart';
import '../widgets/search_field.dart';
import 'invoice_screen.dart';

/// Historial de registros con filtros por fecha y búsqueda en memoria.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key, this.controller});

  final HistoryController? controller;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final TextEditingController _searchController = TextEditingController();

  HistoryController? _controller;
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
      _controller = HistoryController(
        getHistory: dependencies.getHistory,
        deleteParkingRecord: dependencies.deleteParkingRecord,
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

  Widget _buildScaffold(BuildContext context, HistoryController controller) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial'),
        surfaceTintColor: Colors.transparent,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => controller.setStartDate(DateTime.now()),
            tooltip: 'Hoy',
          ),
        ],
      ),
      body: _buildBody(context, controller),
    );
  }

  Widget _buildBody(BuildContext context, HistoryController controller) {
    final records = controller.visibleRecords;
    final hasData = controller.data.records.isNotEmpty;

    if (controller.isLoading && !hasData) {
      return const Center(child: CircularProgressIndicator());
    }

    if (controller.errorMessage != null && !hasData) {
      return ErrorState(
        message: controller.errorMessage!,
        onRetry: controller.load,
      );
    }

    return RefreshIndicator(
      onRefresh: controller.load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          DateRangeSelector(
            startDate: controller.startDate,
            endDate: controller.endDate,
            onPickStart: () => _pickStartDate(controller),
            onPickEnd: () => _pickEndDate(controller),
          ),
          const SizedBox(height: 12),
          SearchField(
            controller: _searchController,
            query: controller.query,
            onChanged: controller.search,
            hintText: 'Buscar por placa, nombre o cédula...',
          ),
          const SizedBox(height: 8),
          if (records.isEmpty)
            EmptyState(
              icon: Icons.receipt_long,
              message: controller.query.trim().isEmpty
                  ? 'No hay registros'
                  : 'No hay coincidencias para la búsqueda',
            )
          else ...[
            Text(
              '${records.length} registro(s)',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 4),
            ...records.map(
              (record) => _buildRecordTile(context, controller, record),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRecordTile(
    BuildContext context,
    HistoryController controller,
    ParkingRecord record,
  ) {
    final typeName = controller.data.typeNameFor(record);

    return Dismissible(
      key: ValueKey(record.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: Colors.red,
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (_) => _confirmDelete(controller, record),
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 4),
        child: ListTile(
          title: Text(typeName),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(record.personName),
              if (record.plate != null)
                Text(
                  record.plate!,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              Text(
                '${Formatters.dateTime(record.checkIn)}'
                '${record.checkOut != null ? ' → ${Formatters.dateTime(record.checkOut!)}' : ' (activo)'}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
          trailing: Text(Formatters.duration(record.duration)),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => InvoiceScreen(
                record: record,
                typeName: typeName,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<bool> _confirmDelete(
    HistoryController controller,
    ParkingRecord record,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Eliminar registro'),
        content: Text('¿Eliminar el registro de ${record.personName}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirm != true) return false;

    final result = await controller.delete(record);
    if (!mounted) return false;

    switch (result) {
      case Failure<void>(:final error):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.message)),
        );
      case Success<void>():
        break;
    }

    // El controlador recarga la lista, así que el Dismissible no debe animar
    // su propia eliminación.
    return false;
  }

  Future<void> _pickStartDate(HistoryController controller) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: controller.startDate,
      firstDate: DateTime(2020),
      lastDate: controller.endDate,
      helpText: 'Fecha inicial',
    );
    if (picked == null || !mounted) return;
    controller.setStartDate(picked);
  }

  Future<void> _pickEndDate(HistoryController controller) async {
    final now = DateTime.now();
    final initial = controller.endDate.isAfter(now)
        ? now
        : controller.endDate;

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: controller.startDate,
      lastDate: now,
      helpText: 'Fecha final',
    );
    if (picked == null || !mounted) return;
    controller.setEndDate(picked);
  }
}
