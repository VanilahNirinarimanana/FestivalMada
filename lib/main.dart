import 'package:flutter/material.dart';

import 'config/application_routes.dart';
import 'config/application_theme.dart';

void main() {
  runApp(const ApplicationFestivalMada());
}

class ApplicationFestivalMada extends StatelessWidget {
  const ApplicationFestivalMada({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FestivalMada',
      theme: ApplicationTheme.themeClair,
      initialRoute: ApplicationRoutes.accueil,
      routes: ApplicationRoutes.routes,
    );
  }
}
