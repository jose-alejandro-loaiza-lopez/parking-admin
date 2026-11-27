import 'package:material_ui/material_ui.dart';

import '../../core/di/app_scope.dart';
import '../../core/utils/formatters.dart';
import '../controllers/reports_controller.dart';
import '../widgets/date_range_selector.dart';
import '../widgets/error_state.dart';
import '../widgets/stat_card.dart';

/// Reportes de ingresos por rango de fechas.
class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key, this.controller});

  final ReportsController? controller;

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  ReportsController? _controller;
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
      _controller = ReportsController(getReport: dependencies.getReport);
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
    ReportsController controller,
  ) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reportes'),
        surfaceTintColor: Colors.transparent,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: controller.setCurrentMonth,
            tooltip: 'Mes actual',
          ),
        ],
      ),
      body: _buildBody(context, controller),
    );
  }

  Widget _buildBody(BuildContext context, ReportsController controller) {
    final data = controller.data;

    if (controller.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (controller.errorMessage != null) {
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
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: StatCard(
                  icon: Icons.attach_money,
                  label: 'Ingresos totales',
                  value: Formatters.currency(data.summary.totalIncome),
                  color: Colors.green,
                  large: true,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  icon: Icons.check_circle,
                  label: 'Vehículos atendidos',
                  value: '${data.summary.completedCount}',
                  color: Colors.blue,
                  large: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (data.incomeByType.isNotEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ingresos por tipo de vehículo',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    ...data.incomeByType.map(
                      (item) => ListTile(
                        dense: true,
                        title: Text(item.typeName),
                        subtitle: Text('${item.count} vehículos'),
                        trailing: Text(
                          Formatters.currency(item.total),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _pickStartDate(ReportsController controller) async {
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

  Future<void> _pickEndDate(ReportsController controller) async {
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
