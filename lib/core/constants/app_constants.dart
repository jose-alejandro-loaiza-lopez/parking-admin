/// Valores globales de configuración de la aplicación.
class AppConstants {
  const AppConstants._();

  static const String appName = 'Parking Admin';
  static const String appVersion = '1.0.0';

  static const String dbName = 'parking_admin.db';
  static const int dbVersion = 2;

  static const String themePreferenceKey = 'themeMode';
  static const String currencySymbol = r'$';

  /// Tipos de vehículo sembrados la primera vez que se crea la base de datos.
  ///
  /// Se guardan como datos crudos (strings) para que la capa de datos sea la
  /// única que conozca el formato de persistencia.
  static const List<({String name, String pricingType, double price})>
      defaultVehicleTypes = [
    (name: 'Bicicleta', pricingType: 'flat_rate', price: 2000),
    (name: 'Moto', pricingType: 'per_hour', price: 3000),
    (name: 'Carro', pricingType: 'per_hour', price: 5000),
  ];
}
