import 'package:flutter_test/flutter_test.dart';
import 'package:parking_admin/domain/entities/parking_record.dart';

void main() {
  final checkIn = DateTime(2026, 6, 15, 10);

  ParkingRecord build({
    String? plate = 'ABC123',
    String personName = 'Ana Pérez',
    String? cedula = '123456',
  }) {
    return ParkingRecord(
      vehicleTypeId: 1,
      plate: plate,
      personName: personName,
      cedula: cedula,
      checkIn: checkIn,
    );
  }

  test('busca sin distinguir mayúsculas en placa, nombre o cédula', () {
    final record = build();

    expect(record.matchesQuery('abc'), isTrue);
    expect(record.matchesQuery('PÉREZ'), isTrue);
    expect(record.matchesQuery('123456'), isTrue);
    expect(record.matchesQuery('xyz'), isFalse);
    expect(record.matchesQuery('   '), isTrue);
  });

  test('calcula la duración contra un instante inyectado', () {
    final record = build();

    expect(
      record.durationAt(checkIn.add(const Duration(minutes: 90))),
      const Duration(minutes: 90),
    );
  });

  test('usa la salida para calcular la duración cuando existe', () {
    final record = build().copyWith(
      checkOut: checkIn.add(const Duration(hours: 2)),
    );

    expect(
      record.durationAt(checkIn.add(const Duration(days: 1))),
      const Duration(hours: 2),
    );
  });

  test('la clave de identidad ignora el nombre y el total', () {
    final first = build();
    final second = ParkingRecord(
      id: 99,
      vehicleTypeId: 2,
      plate: 'ABC123',
      personName: 'Otra persona',
      checkIn: checkIn,
      checkOut: null,
      totalAmount: 1000,
      isActive: true,
    );

    expect(first.identityKey, second.identityKey);
  });

  test('copyWith conserva los valores no indicados', () {
    final record = build();
    final updated = record.copyWith(isActive: false, totalAmount: 5000);

    expect(updated.personName, record.personName);
    expect(updated.checkIn, record.checkIn);
    expect(updated.isActive, isFalse);
    expect(updated.totalAmount, 5000);
  });
}
