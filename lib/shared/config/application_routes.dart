import 'package:go_router/go_router.dart';

import 'package:festivalmada/features/accueil/views/ecran_accueil.dart';
import 'package:festivalmada/features/favoris/views/ecran_favoris.dart';
import 'package:festivalmada/features/festivals/views/ecran_festivals.dart';
import 'package:festivalmada/features/profil/views/ecran_profil.dart';
import 'package:festivalmada/shared/widgets/navigation_principale.dart';

class ApplicationRoutes {
  ApplicationRoutes._();

  static const String accueil = '/accueil';
  static const String festivals = '/festivals';
  static const String favoris = '/favoris';
  static const String profil = '/profil';

  static GoRouter? _routeur;

  static GoRouter get routeur {
    return _routeur ??= GoRouter(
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
}
