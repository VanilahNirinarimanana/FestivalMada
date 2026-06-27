import 'package:flutter/material.dart';

import 'package:festivalmada/shared/config/application_routes.dart';
import 'package:festivalmada/shared/theme/application_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ApplicationFestivalMada());
}

class ApplicationFestivalMada extends StatelessWidget {
  const ApplicationFestivalMada({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'FestivalMada',
      theme: ApplicationTheme.themeClair,
      routerConfig: ApplicationRoutes.routeur,
    );
  }
}
