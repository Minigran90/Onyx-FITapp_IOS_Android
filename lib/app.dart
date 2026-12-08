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
            surface: AppColors.surface,
            error: AppColors.red,
          ),
          useMaterial3: true,
        ),
        routerConfig: _router,
      ),
    );
  }
}
