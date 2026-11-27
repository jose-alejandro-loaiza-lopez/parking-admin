import 'package:material_ui/material_ui.dart';

import '../../domain/entities/app_theme_mode.dart';

extension AppThemeModeMapper on AppThemeMode {
  ThemeMode get themeMode => switch (this) {
        AppThemeMode.light => ThemeMode.light,
        AppThemeMode.dark => ThemeMode.dark,
        AppThemeMode.system => ThemeMode.system,
      };
}
