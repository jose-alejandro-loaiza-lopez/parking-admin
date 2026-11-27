import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:parking_admin/core/di/app_scope.dart';
import 'package:parking_admin/domain/entities/parking_record.dart';
import 'package:parking_admin/presentation/controllers/active_vehicles_controller.dart';
import 'package:parking_admin/presentation/screens/active_vehicles_screen.dart';

import '../support/test_harness.dart';

void main() {
  final now = DateTime(2026, 6, 15, 10);

  ParkingRecord buildRecord() => ParkingRecord(
        id: 1,
        vehicleTypeId: 1,
        plate: 'ABC123',
        personName: 'Ana',
        checkIn: now.subtract(const Duration(hours: 1)),
      );

  Future<TestHarness> pumpScreen(
    WidgetTester tester, {
    List<ParkingRecord>? records,
  }) async {
    final harness = TestHarness(
      records: records ?? [buildRecord()],
      types: TestHarness.defaultTypes,
      now: now,
    );
    final controller = ActiveVehiclesController(
      getDashboard: harness.dependencies.getDashboard,
    );

    await tester.pumpWidget(
      AppScope(
        dependencies: harness.dependencies,
        child: MaterialApp(
          home: ActiveVehiclesScreen(controller: controller),
        ),
      ),
    );

    // La carga es asíncrona; se evita pumpAndSettle porque el reloj en vivo
    // programa un timer periódico.
    await tester.pump();
    await tester.pump();
    return harness;
  }

  testWidgets('muestra métricas y vehículos activos', (tester) async {
    await pumpScreen(tester);

    expect(find.text('Parking Admin'), findsOneWidget);
    expect(find.text('ABC123'), findsOneWidget);
    expect(find.text('Ana'), findsOneWidget);
    expect(find.text('Carro · '), findsOneWidget);
    expect(find.text('Activos'), findsOneWidget);
    expect(find.text('Completados hoy'), findsOneWidget);
    expect(find.text('Ingreso hoy'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('filtra en memoria sin recargar', (tester) async {
    final harness = await pumpScreen(tester);

    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pump();

    expect(find.text('ABC123'), findsNothing);
    expect(
      find.text('No hay coincidencias para la búsqueda'),
      findsOneWidget,
    );
    expect(harness.parking.getActiveCalls, 1);

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('abre la pantalla de salida al tocar un vehículo',
      (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.text('ABC123'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Procesar salida'), findsOneWidget);
    expect(find.text('Total a pagar'), findsOneWidget);
    expect(find.text('Carro'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('muestra el estado vacío sin vehículos', (tester) async {
    await pumpScreen(tester, records: const []);

    expect(find.text('No hay vehículos estacionados'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
  });
}
