import 'package:flutter_test/flutter_test.dart';
import 'package:parking_admin/domain/entities/parking_record.dart';
import 'package:parking_admin/domain/entities/pricing_type.dart';
import 'package:parking_admin/domain/entities/vehicle_type.dart';
import 'package:parking_admin/domain/services/pricing_strategy.dart';

void main() {
  final checkIn = DateTime(2026, 6, 15, 10);

  ParkingRecord recordWith(Duration elapsed) => ParkingRecord(
        vehicleTypeId: 1,
        personName: 'Ana',
        checkIn: checkIn,
        checkOut: checkIn.add(elapsed),
      );

  VehicleType type(PricingType pricingType, double price) => VehicleType(
        id: 1,
        name: 'Tipo',
        pricingType: pricingType,
        price: price,
      );

  final service = PricingService();

  group('PricingService', () {
    test('cobra por hora redondeando hacia arriba', () {
      expect(
        service.calculate(
          recordWith(const Duration(minutes: 61)),
          type(PricingType.perHour, 5000),
        ),
        10000,
      );
    });

    test('no cobra horas si el tiempo es cero', () {
      expect(
        service.calculate(
          recordWith(Duration.zero),
          type(PricingType.perHour, 5000),
        ),
        0,
      );
    });

    test('cobra por minuto', () {
      expect(
        service.calculate(
          recordWith(const Duration(minutes: 61)),
          type(PricingType.perMinute, 100),
        ),
        6100,
      );
    });

    test('cobra por día redondeando hacia arriba', () {
      expect(
        service.calculate(
          recordWith(const Duration(hours: 1)),
          type(PricingType.perDay, 20000),
        ),
        20000,
      );
      expect(
        service.calculate(
          recordWith(const Duration(hours: 25)),
          type(PricingType.perDay, 20000),
        ),
        40000,
      );
    });

    test('cobra tarifa única sin importar el tiempo', () {
      expect(
        service.calculate(
          recordWith(const Duration(days: 3)),
          type(PricingType.flatRate, 2000),
        ),
        2000,
      );
    });

    test('no cobra tipos desconocidos', () {
      expect(
        service.calculate(
          recordWith(const Duration(hours: 1)),
          type(PricingType.unknown, 5000),
        ),
        0,
      );
    });

    test('usa el instante de referencia inyectado', () {
      final active = ParkingRecord(
        vehicleTypeId: 1,
        personName: 'Ana',
        checkIn: checkIn,
      );

      expect(
        service.calculate(
          active,
          type(PricingType.perHour, 5000),
          now: checkIn.add(const Duration(minutes: 121)),
        ),
        15000,
      );
    });
  });

  group('PricingStrategyFactory', () {
    const factory = PricingStrategyFactory();

    test('resuelve una estrategia por tipo', () {
      expect(
        factory.create(PricingType.perHour),
        isA<PerHourPricingStrategy>(),
      );
      expect(
        factory.create(PricingType.perMinute),
        isA<PerMinutePricingStrategy>(),
      );
      expect(
        factory.create(PricingType.perDay),
        isA<PerDayPricingStrategy>(),
      );
      expect(
        factory.create(PricingType.flatRate),
        isA<FlatRatePricingStrategy>(),
      );
      expect(
        factory.create(PricingType.unknown),
        isA<UnknownPricingStrategy>(),
      );
    });
  });
}
