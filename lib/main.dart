import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:festivalmada/features/authentification/services/etat_authentification.dart';
import 'package:festivalmada/shared/config/application_routes.dart';
import 'package:festivalmada/shared/database/service_base_donnees.dart';
import 'package:festivalmada/shared/theme/application_theme.dart';

late final EtatAuthentification etatAuthentificationApplication;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ServiceBaseDonnees.instance.initialiser();

  etatAuthentificationApplication = EtatAuthentification();
  await etatAuthentificationApplication.initialiser();

  runApp(const ApplicationFestivalMada());
}

class ApplicationFestivalMada extends StatefulWidget {
  const ApplicationFestivalMada({super.key});

  @override
  State<ApplicationFestivalMada> createState() =>
      _ApplicationFestivalMadaState();
}

class _ApplicationFestivalMadaState extends State<ApplicationFestivalMada> {
  late final GoRouter _routeur;

  @override
  void initState() {
    super.initState();
    _routeur = ApplicationRoutes.creerRouteur(
      etatAuthentificationApplication,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'FestivalMada',
      theme: ApplicationTheme.themeClair,
      routerConfig: _routeur,
    );
  }
}
