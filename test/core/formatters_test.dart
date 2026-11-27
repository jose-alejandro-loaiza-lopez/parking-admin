import 'package:flutter_test/flutter_test.dart';
import 'package:parking_admin/core/utils/formatters.dart';

void main() {
  group('Formatters.duration', () {
    test('muestra solo segundos cuando es menor a un minuto', () {
      expect(Formatters.duration(const Duration(seconds: 0)), '0s');
      expect(Formatters.duration(const Duration(seconds: 45)), '45s');
    });

    test('compone minutos y segundos', () {
      expect(Formatters.duration(const Duration(seconds: 65)), '1m 5s');
    });

    test('compone días, horas, minutos y segundos', () {
      expect(
        Formatters.duration(
          const Duration(days: 1, hours: 2, minutes: 3, seconds: 4),
        ),
        '1d 2h 3m 4s',
      );
    });

    test('omite las unidades en cero', () {
      expect(Formatters.duration(const Duration(hours: 2)), '2h');
    });
  });

  group('Formatters de fecha', () {
    test('formatea fecha corta', () {
      expect(Formatters.date(DateTime(2026, 1, 5)), '05/01/2026');
    });

    test('formatea fecha y hora', () {
      expect(
        Formatters.dateTime(DateTime(2026, 1, 5, 9, 7)),
        '05/01/2026 09:07',
      );
    });
  });

  test('formatea moneda sin decimales', () {
    final formatted = Formatters.currency(5000);
    expect(formatted, contains('5.000'));
    expect(formatted, isNot(contains(',00')));
  });

  test('capitaliza la primera letra', () {
    expect(Formatters.capitalize('carro'), 'Carro');
    expect(Formatters.capitalize(''), '');
  });
}
