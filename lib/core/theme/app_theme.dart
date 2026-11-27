import 'package:material_ui/material_ui.dart';

/// Tema visual de la aplicación (Material 3).
class AppTheme {
  const AppTheme._();

  static const Color _seed = Colors.indigo;

  static ThemeData light() => _build(Brightness.light);

  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) => ThemeData(
        colorSchemeSeed: _seed,
        useMaterial3: true,
        brightness: brightness,
      );
}
