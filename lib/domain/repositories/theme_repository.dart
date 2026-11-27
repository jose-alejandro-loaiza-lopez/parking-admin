import '../entities/app_theme_mode.dart';

/// Persistencia de preferencias visuales.
abstract interface class ThemeRepository {
  Future<AppThemeMode> loadThemeMode();

  Future<void> saveThemeMode(AppThemeMode mode);
}
