import 'package:go_router/go_router.dart';

import 'package:festivalmada/features/accueil/views/ecran_accueil.dart';
import 'package:festivalmada/features/authentification/services/etat_authentification.dart';
import 'package:festivalmada/features/authentification/views/connexion_view.dart';
import 'package:festivalmada/features/authentification/views/inscription_view.dart';
import 'package:festivalmada/features/favoris/views/ecran_favoris.dart';
import 'package:festivalmada/features/festivals/views/ecran_festivals.dart';
import 'package:festivalmada/features/profil/views/ecran_profil.dart';
import 'package:festivalmada/shared/widgets/navigation_principale.dart';

class ApplicationRoutes {
  ApplicationRoutes._();

  static const String connexion = '/connexion';
  static const String inscription = '/inscription';
  static const String accueil = '/accueil';
  static const String festivals = '/festivals';
  static const String favoris = '/favoris';
  static const String profil = '/profil';

  static GoRouter creerRouteur(EtatAuthentification etatAuthentification) {
    return GoRouter(
      initialLocation: connexion,
      refreshListenable: etatAuthentification,
      redirect: (context, state) {
        if (!etatAuthentification.initialise) {
          return null;
        }

        final chemin = state.matchedLocation;
        final estRouteAuth =
            chemin == connexion || chemin == inscription;

        if (!etatAuthentification.connecte && !estRouteAuth) {
          return connexion;
        }

        if (etatAuthentification.connecte && estRouteAuth) {
          return accueil;
        }

        return null;
      },
      routes: [
        GoRoute(
          path: connexion,
          builder: (context, state) => ConnexionView(
            etatAuthentification: etatAuthentification,
          ),
        ),
        GoRoute(
          path: inscription,
          builder: (context, state) => InscriptionView(
            etatAuthentification: etatAuthentification,
          ),
        ),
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
                  builder: (context, state) => EcranProfil(
                    etatAuthentification: etatAuthentification,
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
