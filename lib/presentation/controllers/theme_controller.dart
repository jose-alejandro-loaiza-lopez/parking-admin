import 'package:flutter/foundation.dart';

import '../../domain/entities/app_theme_mode.dart';
import '../../domain/repositories/theme_repository.dart';

/// Mantiene el tema elegido y lo persiste (patrón Observer).
class ThemeController extends ChangeNotifier {
  ThemeController(this._repository);

  final ThemeRepository _repository;

  AppThemeMode _mode = AppThemeMode.light;

  AppThemeMode get mode => _mode;

  Future<void> initialize() async {
    _mode = await _repository.loadThemeMode();
    notifyListeners();
  }

  Future<void> setMode(AppThemeMode mode) async {
    if (_mode == mode) return;
    _mode = mode;
    notifyListeners();
    await _repository.saveThemeMode(mode);
  }
}
