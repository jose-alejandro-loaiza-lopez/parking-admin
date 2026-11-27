import 'package:flutter_test/flutter_test.dart';
import 'package:parking_admin/domain/entities/pricing_type.dart';
import 'package:parking_admin/domain/entities/vehicle_type.dart';
import 'package:parking_admin/domain/services/vehicle_type_guesser.dart';

void main() {
  const guesser = VehicleTypeGuesser();

  const types = [
    VehicleType(
      id: 1,
      name: 'Carro',
      pricingType: PricingType.perHour,
      price: 5000,
    ),
    VehicleType(
      id: 2,
      name: 'Moto',
      pricingType: PricingType.perHour,
      price: 3000,
    ),
    VehicleType(
      id: 3,
      name: 'Bicicleta',
      pricingType: PricingType.flatRate,
      price: 2000,
    ),
  ];

  test('sin placa sugiere bicicleta', () {
    expect(guesser.guess(plate: '', types: types)?.name, 'Bicicleta');
    expect(guesser.guess(plate: '   ', types: types)?.name, 'Bicicleta');
  });

  test('placa que termina en número sugiere carro', () {
    expect(guesser.guess(plate: 'ABC123', types: types)?.name, 'Carro');
  });

  test('placa que termina en letra sugiere moto', () {
    expect(guesser.guess(plate: 'ABC12A', types: types)?.name, 'Moto');
  });

  test('devuelve null si el tipo sugerido no existe', () {
    const onlyCar = [
      VehicleType(
        id: 1,
        name: 'Carro',
        pricingType: PricingType.perHour,
        price: 5000,
      ),
    ];

    expect(guesser.guess(plate: '', types: onlyCar), isNull);
    expect(guesser.guess(plate: 'ABC12A', types: onlyCar), isNull);
  });
}
