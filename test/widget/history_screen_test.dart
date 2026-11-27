import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:parking_admin/core/di/app_scope.dart';
import 'package:parking_admin/domain/entities/parking_record.dart';
import 'package:parking_admin/presentation/controllers/history_controller.dart';
import 'package:parking_admin/presentation/screens/history_screen.dart';

import '../support/test_harness.dart';

void main() {
  final now = DateTime(2026, 6, 15, 10);

  testWidgets('lista registros y filtra por búsqueda', (tester) async {
    final harness = TestHarness(
      records: [
        ParkingRecord(
          id: 1,
          vehicleTypeId: 1,
          plate: 'ABC123',
          personName: 'Ana',
          checkIn: now,
          checkOut: now.add(const Duration(hours: 1)),
          totalAmount: 5000,
          isActive: false,
        ),
        ParkingRecord(
          id: 2,
          vehicleTypeId: 2,
          plate: 'XYZ999',
          personName: 'Luis',
          checkIn: now,
        ),
      ],
      types: TestHarness.defaultTypes,
      now: now,
    );

    final controller = HistoryController(
      getHistory: harness.dependencies.getHistory,
      deleteParkingRecord: harness.dependencies.deleteParkingRecord,
      initialDate: now,
    );

    await tester.pumpWidget(
      AppScope(
        dependencies: harness.dependencies,
        child: MaterialApp(
          home: HistoryScreen(controller: controller),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('2 registro(s)'), findsOneWidget);
    expect(find.text('Ana'), findsOneWidget);
    expect(find.text('Luis'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'luis');
    await tester.pump();

    expect(find.text('Ana'), findsNothing);
    expect(find.text('Luis'), findsOneWidget);
    expect(find.text('1 registro(s)'), findsOneWidget);
  });
}
