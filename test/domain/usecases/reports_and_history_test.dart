import 'package:flutter_test/flutter_test.dart';
import 'package:parking_admin/domain/entities/income_by_type.dart';
import 'package:parking_admin/domain/entities/parking_record.dart';
import 'package:parking_admin/domain/entities/pricing_type.dart';
import 'package:parking_admin/domain/entities/vehicle_type.dart';
import 'package:parking_admin/domain/usecases/get_history.dart';
import 'package:parking_admin/domain/usecases/get_report.dart';

import '../../fakes/fake_parking_repository.dart';
import '../../fakes/fake_vehicle_type_repository.dart';

void main() {
  final now = DateTime(2026, 6, 15, 10);

  const car = VehicleType(
    id: 1,
    name: 'Carro',
    pricingType: PricingType.perHour,
    price: 5000,
  );

  ParkingRecord completed({required int id, required double total}) {
    return ParkingRecord(
      id: id,
      vehicleTypeId: 1,
      plate: 'ABC$id',
      personName: 'Persona $id',
      checkIn: now.subtract(const Duration(hours: 2)),
      checkOut: now.subtract(const Duration(hours: 1)),
      totalAmount: total,
      isActive: false,
    );
  }

  test('el historial trae registros y tipos en paralelo', () async {
    final parking = FakeParkingRepository(
      records: [completed(id: 1, total: 5000)],
    );
    final types = FakeVehicleTypeRepository(types: const [car]);

    final useCase = GetHistory(
      parkingRepository: parking,
      vehicleTypeRepository: types,
    );

    final data = await useCase(
      start: DateTime(2026, 6, 15),
      end: DateTime(2026, 6, 15, 23, 59, 59),
    );

    expect(data.records, hasLength(1));
    expect(data.typeNameFor(data.records.single), 'Carro');
    expect(parking.getByDateRangeCalls, 1);
    expect(types.getAllCalls, 1);
  });

  test('el reporte usa una sola consulta de totales', () async {
    final parking = FakeParkingRepository(
      records: [
        completed(id: 1, total: 5000),
        completed(id: 2, total: 7000),
      ],
      incomeByType: const [
        IncomeByType(typeName: 'Carro', count: 2, total: 12000),
      ],
    );

    final useCase = GetReport(parkingRepository: parking);

    final data = await useCase(
      start: DateTime(2026, 6, 1),
      end: DateTime(2026, 6, 30, 23, 59, 59),
    );

    expect(data.summary.completedCount, 2);
    expect(data.summary.totalIncome, 12000);
    expect(data.incomeByType.single.typeName, 'Carro');
    expect(parking.getSummaryCalls, 1);
    expect(parking.getIncomeByTypeCalls, 1);
  });
}
