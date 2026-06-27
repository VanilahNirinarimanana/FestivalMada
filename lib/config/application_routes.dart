import 'package:go_router/go_router.dart';

import '../views/ecran_accueil.dart';
import '../views/ecran_favoris.dart';
import '../views/ecran_festivals.dart';
import '../views/ecran_profil.dart';
import '../widgets/navigation_principale.dart';

class ApplicationRoutes {
  ApplicationRoutes._();

  static const String accueil = '/accueil';
  static const String festivals = '/festivals';
  static const String favoris = '/favoris';
  static const String profil = '/profil';

  static final GoRouter routeur = GoRouter(
    initialLocation: accueil,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return NavigationPrincipale(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: accueil,
                builder: (context, state) => const EcranAccueil(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: festivals,
                builder: (context, state) => const EcranFestivals(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: favoris,
                builder: (context, state) => const EcranFavoris(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: profil,
                builder: (context, state) => const EcranProfil(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
