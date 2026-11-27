import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:parking_admin/core/di/app_scope.dart';
import 'package:parking_admin/presentation/controllers/check_in_controller.dart';
import 'package:parking_admin/presentation/screens/check_in_screen.dart';

import '../support/test_harness.dart';

void main() {
  final now = DateTime(2026, 6, 15, 10);

  testWidgets('registra un ingreso desde el formulario', (tester) async {
    final harness = TestHarness(
      types: TestHarness.defaultTypes,
      now: now,
    );
    final controller = CheckInController(
      getVehicleTypes: harness.dependencies.getVehicleTypes,
      registerCheckIn: harness.dependencies.registerCheckIn,
      vehicleTypeGuesser: harness.dependencies.vehicleTypeGuesser,
    );

    await tester.pumpWidget(
      AppScope(
        dependencies: harness.dependencies,
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => CheckInScreen(controller: controller),
                    ),
                  ),
                  child: const Text('abrir'),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();

    // Placa, nombre y cédula.
    final fields = find.byType(TextFormField);
    expect(fields, findsNWidgets(3));

    await tester.enterText(fields.at(1), 'Ana Pérez');
    await tester.tap(
      find.widgetWithText(FilledButton, 'Registrar ingreso'),
    );
    await tester.pumpAndSettle();

    expect(harness.parking.records, hasLength(1));
    expect(harness.parking.records.single.personName, 'Ana Pérez');
    expect(harness.parking.records.single.plate, isNull);
    expect(find.text('abrir'), findsOneWidget);
  });
}
