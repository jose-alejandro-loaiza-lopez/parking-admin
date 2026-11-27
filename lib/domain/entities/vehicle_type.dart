import 'pricing_type.dart';

/// Tipo de vehículo con su tarifa.
class VehicleType {
  const VehicleType({
    this.id,
    required this.name,
    required this.pricingType,
    required this.price,
    this.isCustom = false,
    this.isDefault = false,
  });

  final int? id;
  final String name;
  final PricingType pricingType;
  final double price;
  final bool isCustom;
  final bool isDefault;

  String get pricingLabel => pricingType.label;

  VehicleType copyWith({
    int? id,
    String? name,
    PricingType? pricingType,
    double? price,
    bool? isCustom,
    bool? isDefault,
  }) {
    return VehicleType(
      id: id ?? this.id,
      name: name ?? this.name,
      pricingType: pricingType ?? this.pricingType,
      price: price ?? this.price,
      isCustom: isCustom ?? this.isCustom,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is VehicleType &&
        other.id == id &&
        other.name == name &&
        other.pricingType == pricingType &&
        other.price == price &&
        other.isCustom == isCustom &&
        other.isDefault == isDefault;
  }

  @override
  int get hashCode =>
      Object.hash(id, name, pricingType, price, isCustom, isDefault);
}
