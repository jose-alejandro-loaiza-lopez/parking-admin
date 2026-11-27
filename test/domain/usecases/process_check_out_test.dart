import 'package:flutter_test/flutter_test.dart';
import 'package:parking_admin/core/error/app_exception.dart';
import 'package:parking_admin/domain/entities/parking_record.dart';
import 'package:parking_admin/domain/entities/pricing_type.dart';
import 'package:parking_admin/domain/entities/vehicle_type.dart';
import 'package:parking_admin/domain/services/pricing_strategy.dart';
import 'package:parking_admin/domain/usecases/process_check_out.dart';

import '../../fakes/fake_parking_repository.dart';

void main() {
  final checkIn = DateTime(2026, 6, 15, 10);
  final now = checkIn.add(const Duration(minutes: 61));

  late FakeParkingRepository parking;
  late ProcessCheckOut processCheckOut;

  const car = VehicleType(
    id: 1,
    name: 'Carro',
    pricingType: PricingType.perHour,
    price: 5000,
  );

  setUp(() {
    parking = FakeParkingRepository();
    processCheckOut = ProcessCheckOut(
      parkingRepository: parking,
      pricingService: PricingService(),
      clock: () => now,
    );
  });

  test('calcula el cobro y cierra el registro', () async {
    final record = ParkingRecord(
      id: 10,
      vehicleTypeId: 1,
      plate: 'ABC123',
      personName: 'Ana',
      checkIn: checkIn,
    );
    parking.records.add(record);

    final result = await processCheckOut(
      record: record,
      vehicleType: car,
    );

    expect(result.isSuccess, isTrue);
    expect(result.valueOrNull?.amount, 10000);

    final updated = parking.records.single;
    expect(updated.checkOut, now);
    expect(updated.totalAmount, 10000);
    expect(updated.isActive, isFalse);
    expect(parking.updateCalls, 1);
  });

  test('no procesa dos veces el mismo registro', () async {
    final record = ParkingRecord(
      id: 10,
      vehicleTypeId: 1,
      personName: 'Ana',
      checkIn: checkIn,
      checkOut: checkIn.add(const Duration(hours: 1)),
      totalAmount: 5000,
      isActive: false,
    );

    final result = await processCheckOut(
      record: record,
      vehicleType: car,
    );

    expect(result.isFailure, isTrue);
    expect(result.errorOrNull, isA<ValidationException>());
    expect(parking.updateCalls, 0);
  });
}
