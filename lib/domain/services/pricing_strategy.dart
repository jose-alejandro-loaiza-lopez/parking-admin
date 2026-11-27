import '../entities/parking_record.dart';
import '../entities/pricing_type.dart';
import '../entities/vehicle_type.dart';

/// Estrategia de cálculo del valor a pagar.
///
/// Patrón Strategy: cada forma de cobro encapsula su propia fórmula y el
/// servicio de precios solo delega en la estrategia correspondiente.
abstract interface class PricingStrategy {
  double calculate(Duration duration, double price);
}

/// Horas completas o fracción, multiplicadas por la tarifa.
final class PerHourPricingStrategy implements PricingStrategy {
  const PerHourPricingStrategy();

  @override
  double calculate(Duration duration, double price) {
    final billableHours = (duration.inMinutes / 60.0).ceil();
    return billableHours * price;
  }
}

/// Minutos transcurridos multiplicados por la tarifa.
final class PerMinutePricingStrategy implements PricingStrategy {
  const PerMinutePricingStrategy();

  @override
  double calculate(Duration duration, double price) {
    return duration.inMinutes * price;
  }
}

/// Días completos o fracción, multiplicados por la tarifa.
final class PerDayPricingStrategy implements PricingStrategy {
  const PerDayPricingStrategy();

  @override
  double calculate(Duration duration, double price) {
    final billableDays = (duration.inHours / 24.0).ceil();
    return billableDays * price;
  }
}

/// Tarifa fija sin importar el tiempo.
final class FlatRatePricingStrategy implements PricingStrategy {
  const FlatRatePricingStrategy();

  @override
  double calculate(Duration duration, double price) => price;
}

/// Tipos desconocidos (datos antiguos o corruptos) no generan cobro.
final class UnknownPricingStrategy implements PricingStrategy {
  const UnknownPricingStrategy();

  @override
  double calculate(Duration duration, double price) => 0;
}

/// Patrón Factory: resuelve la estrategia a partir del tipo de cobro.
class PricingStrategyFactory {
  const PricingStrategyFactory();

  static const Map<PricingType, PricingStrategy> _strategies = {
    PricingType.perHour: PerHourPricingStrategy(),
    PricingType.perMinute: PerMinutePricingStrategy(),
    PricingType.perDay: PerDayPricingStrategy(),
    PricingType.flatRate: FlatRatePricingStrategy(),
    PricingType.unknown: UnknownPricingStrategy(),
  };

  PricingStrategy create(PricingType type) =>
      _strategies[type] ?? const UnknownPricingStrategy();
}

/// Servicio de dominio que calcula el valor de un registro.
class PricingService {
  PricingService({PricingStrategyFactory? factory})
      : _factory = factory ?? const PricingStrategyFactory();

  final PricingStrategyFactory _factory;

  double calculate(
    ParkingRecord record,
    VehicleType type, {
    DateTime? now,
  }) {
    final duration = record.durationAt(now ?? DateTime.now());
    return _factory.create(type.pricingType).calculate(duration, type.price);
  }
}
