import 'package:flutter_test/flutter_test.dart';
import 'package:parking_admin/domain/entities/parking_record.dart';
import 'package:parking_admin/domain/entities/pricing_type.dart';
import 'package:parking_admin/domain/entities/vehicle_type.dart';
import 'package:parking_admin/domain/usecases/get_dashboard.dart';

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
  const motorcycle = VehicleType(
    id: 2,
    name: 'Moto',
    pricingType: PricingType.perHour,
    price: 3000,
  );

  test('combina activos, catálogo y totales del día', () async {
    final active = ParkingRecord(
      id: 1,
      vehicleTypeId: 1,
      plate: 'ABC123',
      personName: 'Ana',
      checkIn: now.subtract(const Duration(hours: 1)),
    );
    final completedToday = ParkingRecord(
      id: 2,
      vehicleTypeId: 2,
      personName: 'Luis',
      checkIn: now.subtract(const Duration(hours: 3)),
      checkOut: now.subtract(const Duration(hours: 1)),
      totalAmount: 6000,
      isActive: false,
    );
    final completedYesterday = ParkingRecord(
      id: 3,
      vehicleTypeId: 1,
      personName: 'Marta',
      checkIn: now.subtract(const Duration(days: 2)),
      checkOut: now.subtract(const Duration(days: 1)),
      totalAmount: 9000,
      isActive: false,
    );

    final parking = FakeParkingRepository(
      records: [active, completedToday, completedYesterday],
    );
    final types = FakeVehicleTypeRepository(types: const [car, motorcycle]);

    final useCase = GetDashboard(
      parkingRepository: parking,
      vehicleTypeRepository: types,
      clock: () => now,
    );

    final data = await useCase();

    expect(data.activeCount, 1);
    expect(data.activeRecords.single, active);
    expect(data.vehicleTypesById.keys, containsAll([1, 2]));
    expect(data.typeNameFor(active), 'Carro');
    expect(data.today.completedCount, 1);
    expect(data.today.totalIncome, 6000);

    // Una lectura de activos, una del catálogo y una agregada del día.
    expect(parking.getActiveCalls, 1);
    expect(parking.getSummaryCalls, 1);
    expect(types.getAllCalls, 1);
  });
}
