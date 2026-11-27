import 'package:parking_admin/domain/entities/app_theme_mode.dart';
import 'package:parking_admin/domain/repositories/theme_repository.dart';

class FakeThemeRepository implements ThemeRepository {
  FakeThemeRepository({this.mode = AppThemeMode.light});

  AppThemeMode mode;
  int saveCalls = 0;

  @override
  Future<AppThemeMode> loadThemeMode() async => mode;

  @override
  Future<void> saveThemeMode(AppThemeMode newMode) async {
    saveCalls++;
    mode = newMode;
  }
}
