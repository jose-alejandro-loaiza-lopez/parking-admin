import 'package:flutter_test/flutter_test.dart';
import 'package:parking_admin/core/error/app_exception.dart';
import 'package:parking_admin/domain/entities/check_in_request.dart';
import 'package:parking_admin/domain/entities/pricing_type.dart';
import 'package:parking_admin/domain/entities/vehicle_type.dart';
import 'package:parking_admin/domain/usecases/register_check_in.dart';

import '../../fakes/fake_parking_repository.dart';
import '../../fakes/fake_vehicle_type_repository.dart';

void main() {
  final now = DateTime(2026, 6, 15, 10);

  late FakeParkingRepository parking;
  late FakeVehicleTypeRepository types;
  late RegisterCheckIn registerCheckIn;

  const car = VehicleType(
    id: 1,
    name: 'Carro',
    pricingType: PricingType.perHour,
    price: 5000,
  );

  setUp(() {
    parking = FakeParkingRepository();
    types = FakeVehicleTypeRepository(types: const [car]);
    registerCheckIn = RegisterCheckIn(
      parkingRepository: parking,
      vehicleTypeRepository: types,
      clock: () => now,
    );
  });

  test('registra un ingreso normalizando placa y datos opcionales', () async {
    final result = await registerCheckIn(
      const CheckInRequest(
        vehicleTypeId: 1,
        plate: '  abc123  ',
        personName: '  Ana Pérez  ',
        cedula: '   ',
      ),
    );

    expect(result.isSuccess, isTrue);
    final record = result.valueOrNull!;
    expect(record.id, isNotNull);
    expect(record.plate, 'ABC123');
    expect(record.personName, 'Ana Pérez');
    expect(record.cedula, isNull);
    expect(record.checkIn, now);
    expect(record.isActive, isTrue);
    expect(parking.addCalls, 1);
    expect(parking.records.single, record);
  });

  test('permite registrar sin placa ni cédula', () async {
    final result = await registerCheckIn(
      const CheckInRequest(
        vehicleTypeId: 1,
        plate: '',
        personName: 'Pedro',
      ),
    );

    expect(result.valueOrNull?.plate, isNull);
    expect(result.valueOrNull?.cedula, isNull);
  });

  test('rechaza un nombre vacío sin tocar el repositorio', () async {
    final result = await registerCheckIn(
      const CheckInRequest(
        vehicleTypeId: 1,
        plate: 'ABC123',
        personName: '   ',
      ),
    );

    expect(result.isFailure, isTrue);
    expect(result.errorOrNull, isA<ValidationException>());
    expect(parking.addCalls, 0);
  });

  test('rechaza el registro si no hay tipo de vehículo', () async {
    final result = await registerCheckIn(
      const CheckInRequest(plate: 'ABC123', personName: 'Ana'),
    );

    expect(result.isFailure, isTrue);
    expect(result.errorOrNull, isA<ValidationException>());
    expect(parking.addCalls, 0);
  });

  test('crea un tipo personalizado al vuelo', () async {
    final result = await registerCheckIn(
      const CheckInRequest(
        customType: NewVehicleType(
          name: '  Bus  ',
          pricingType: PricingType.perDay,
          price: 12000,
        ),
        plate: 'BUS01',
        personName: 'Empresa',
      ),
    );

    expect(result.isSuccess, isTrue);
    expect(types.addCalls, 1);
    final createdType = types.types.firstWhere(
      (type) => type.name == 'Bus',
    );
    expect(createdType.isCustom, isTrue);
    expect(createdType.pricingType, PricingType.perDay);
    expect(result.valueOrNull?.vehicleTypeId, createdType.id);
  });

  test('rechaza un tipo personalizado sin nombre', () async {
    final result = await registerCheckIn(
      const CheckInRequest(
        customType: NewVehicleType(
          name: ' ',
          pricingType: PricingType.perHour,
          price: 1000,
        ),
        plate: 'X',
        personName: 'Ana',
      ),
    );

    expect(result.isFailure, isTrue);
    expect(types.addCalls, 0);
  });

  test('rechaza un precio negativo', () async {
    final result = await registerCheckIn(
      const CheckInRequest(
        customType: NewVehicleType(
          name: 'Bus',
          pricingType: PricingType.perHour,
          price: -1,
        ),
        plate: 'X',
        personName: 'Ana',
      ),
    );

    expect(result.isFailure, isTrue);
    expect(result.errorOrNull, isA<ValidationException>());
  });
}
