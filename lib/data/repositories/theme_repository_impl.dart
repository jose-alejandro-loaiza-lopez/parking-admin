import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import '../../domain/entities/app_theme_mode.dart';
import '../../domain/repositories/theme_repository.dart';

/// Persistencia del tema con `SharedPreferences`.
class ThemeRepositoryImpl implements ThemeRepository {
  @override
  Future<AppThemeMode> loadThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    return AppThemeMode.fromStorage(
      prefs.getString(AppConstants.themePreferenceKey),
    );
  }

  @override
  Future<void> saveThemeMode(AppThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      AppConstants.themePreferenceKey,
      mode.storageValue,
    );
  }
}
