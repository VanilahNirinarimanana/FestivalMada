import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';

import 'package:festivalmada/features/authentification/services/etat_authentification.dart';
import 'package:festivalmada/features/notifications/services/etat_notifications.dart';
import 'package:festivalmada/features/parametres/services/etat_parametres.dart';
import 'package:festivalmada/shared/config/application_routes.dart';
import 'package:festivalmada/shared/database/service_base_donnees.dart';
import 'package:festivalmada/shared/theme/application_theme.dart';

EtatAuthentification etatAuthentificationApplication = EtatAuthentification();
EtatParametres etatParametresApplication = EtatParametres();
EtatNotifications etatNotificationsApplication = EtatNotifications();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ServiceBaseDonnees.instance.initialiser();
  await _initialiserApplication();
  runApp(const ApplicationFestivalMada());
}

Future<void> _initialiserApplication() async {
  await etatAuthentificationApplication.initialiser();
  await etatParametresApplication.initialiser();
  final utilisateur = etatAuthentificationApplication.utilisateur;
  if (utilisateur?.id != null) {
    await etatNotificationsApplication.initialiser(utilisateur!.id!);
  }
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
    _initialiserParametresSiNecessaire();
  }

  Future<void> _initialiserParametresSiNecessaire() async {
    if (etatParametresApplication.initialise) {
      return;
    }

    await etatParametresApplication.initialiser();
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        etatParametresApplication,
        etatNotificationsApplication,
      ]),
      builder: (context, _) {
        return MaterialApp.router(
          title: 'FestivalMada',
          theme: ApplicationTheme.themeClair,
          darkTheme: ApplicationTheme.themeSombre,
          themeMode: etatParametresApplication.themeMode,
          locale: etatParametresApplication.locale,
          supportedLocales: const [
            Locale('fr'),
            Locale('en'),
          ],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          routerConfig: _routeur,
        );
      },
    );
  }
}
