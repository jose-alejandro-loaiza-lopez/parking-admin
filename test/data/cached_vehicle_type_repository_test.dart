import 'package:flutter_test/flutter_test.dart';
import 'package:parking_admin/data/repositories/cached_vehicle_type_repository.dart';
import 'package:parking_admin/domain/entities/pricing_type.dart';
import 'package:parking_admin/domain/entities/vehicle_type.dart';

import '../fakes/fake_vehicle_type_repository.dart';

void main() {
  const car = VehicleType(
    id: 1,
    name: 'Carro',
    pricingType: PricingType.perHour,
    price: 5000,
  );

  test('sirve el catálogo desde memoria en lecturas repetidas', () async {
    final inner = FakeVehicleTypeRepository(types: const [car]);
    final cached = CachedVehicleTypeRepository(inner);

    final first = await cached.getAll();
    final second = await cached.getAll();

    expect(first, same(second));
    expect(inner.getAllCalls, 1);
  });

  test('invalida la caché al crear un tipo', () async {
    final inner = FakeVehicleTypeRepository(types: const [car]);
    final cached = CachedVehicleTypeRepository(inner);

    await cached.getAll();
    await cached.add(
      const VehicleType(
        name: 'Bus',
        pricingType: PricingType.perDay,
        price: 12000,
        isCustom: true,
      ),
    );

    final types = await cached.getAll();
    expect(types, hasLength(2));
    expect(inner.getAllCalls, 2);
  });

  test('invalida la caché al actualizar, borrar o insertar en lote', () async {
    final inner = FakeVehicleTypeRepository(types: const [car]);
    final cached = CachedVehicleTypeRepository(inner);

    await cached.getAll();
    await cached.update(car.copyWith(price: 6000));
    await cached.getAll();
    expect(inner.getAllCalls, 2);

    await cached.delete(1);
    await cached.getAll();
    expect(inner.getAllCalls, 3);

    await cached.addAll(const [
      VehicleType(
        name: 'Camión',
        pricingType: PricingType.perDay,
        price: 20000,
      ),
    ]);
    await cached.getAll();
    expect(inner.getAllCalls, 4);
  });

  test('devuelve una lista inmutable', () async {
    final cached = CachedVehicleTypeRepository(
      FakeVehicleTypeRepository(types: const [car]),
    );

    final types = await cached.getAll();

    expect(
      () => types.add(car),
      throwsUnsupportedError,
    );
  });
}
