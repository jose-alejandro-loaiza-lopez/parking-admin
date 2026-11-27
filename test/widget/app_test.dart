import 'package:flutter_test/flutter_test.dart';
import 'package:parking_admin/app.dart';
import 'package:parking_admin/presentation/controllers/theme_controller.dart';

import '../support/test_harness.dart';

void main() {
  testWidgets('arranca y navega entre las pestañas principales',
      (tester) async {
    final harness = TestHarness(
      types: TestHarness.defaultTypes,
      now: DateTime(2026, 6, 15, 10),
    );
    final themeController = ThemeController(harness.theme);

    await tester.pumpWidget(
      ParkingApp(
        dependencies: harness.dependencies,
        themeController: themeController,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Parking Admin'), findsOneWidget);
    expect(find.text('Activos'), findsWidgets);
    expect(find.text('Historial'), findsOneWidget);
    expect(find.text('Reportes'), findsOneWidget);
    expect(find.text('Ajustes'), findsOneWidget);

    await tester.tap(find.text('Reportes'));
    await tester.pumpAndSettle();

    expect(find.text('Ingresos totales'), findsOneWidget);
    expect(find.text('Vehículos atendidos'), findsOneWidget);
  });
}
