import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'data/app_repository.dart';
import 'navigation/app_router.dart';
import 'theme/app_colors.dart';

class OnyxFitApp extends StatefulWidget {
  const OnyxFitApp({super.key, required this.repository});

  final AppRepository repository;

  @override
  State<OnyxFitApp> createState() => _OnyxFitAppState();
}

class _OnyxFitAppState extends State<OnyxFitApp> {
  late final GoRouter _router = createAppRouter(widget.repository);

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: widget.repository,
      child: MaterialApp.router(
        title: 'Onyx FIT',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: Brightness.dark,
          scaffoldBackgroundColor: AppColors.black,
          colorScheme: const ColorScheme.dark(
            primary: AppColors.yellow,
            secondary: AppColors.orange,
            tertiary: AppColors.violet,
            surface: AppColors.surfaceElevated,
            onSurface: AppColors.white,
            error: AppColors.red,
          ),
          cardTheme: CardThemeData(
            color: AppColors.surfaceElevated,
            surfaceTintColor: AppColors.orange.withValues(alpha: 0.1),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: AppColors.outline),
            ),
          ),
          dialogTheme: DialogThemeData(
            backgroundColor: AppColors.surfaceElevated,
            surfaceTintColor: const Color(0x00000000),
          ),
          bottomSheetTheme: const BottomSheetThemeData(
            backgroundColor: AppColors.surfaceElevated,
            surfaceTintColor: Color(0x00000000),
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0x00000000),
            elevation: 0,
            scrolledUnderElevation: 0,
            foregroundColor: AppColors.white,
            surfaceTintColor: Color(0x00000000),
          ),
          snackBarTheme: const SnackBarThemeData(
            backgroundColor: AppColors.surfaceHigh,
            contentTextStyle: TextStyle(color: AppColors.white),
          ),
          useMaterial3: true,
        ),
        routerConfig: _router,
      ),
    );
  }
}
