import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/di/app_dependencies.dart';
import '../../core/di/app_scope.dart';
import '../../core/theme/app_theme.dart';
import '../presentation/controllers/theme_controller.dart';
import '../presentation/screens/home_shell.dart';
import '../presentation/theme/theme_mode_mapper.dart';

/// Raíz de la aplicación.
class ParkingApp extends StatelessWidget {
  const ParkingApp({
    super.key,
    required this.dependencies,
    required this.themeController,
  });

  final AppDependencies dependencies;
  final ThemeController themeController;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      dependencies: dependencies,
      child: ListenableBuilder(
        listenable: themeController,
        builder: (context, _) {
          return MaterialApp(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            themeMode: themeController.mode.themeMode,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            home: HomeShell(themeController: themeController),
          );
        },
      ),
    );
  }
}
