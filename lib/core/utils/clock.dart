/// Fuente de tiempo inyectable.
///
/// Permite que los casos de uso sean deterministas en las pruebas sin recurrir
/// a esperas reales.
typedef Clock = DateTime Function();

/// Implementación por defecto basada en el reloj del sistema.
DateTime systemClock() => DateTime.now();
