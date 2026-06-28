import 'package:go_router/go_router.dart';

import 'package:festivalmada/features/accueil/views/ecran_accueil.dart';
import 'package:festivalmada/features/authentification/services/etat_authentification.dart';
import 'package:festivalmada/features/authentification/views/connexion_view.dart';
import 'package:festivalmada/features/authentification/views/inscription_view.dart';
import 'package:festivalmada/features/favoris/views/ecran_favoris.dart';
import 'package:festivalmada/features/festivals/views/ajouter_festival_view.dart';
import 'package:festivalmada/features/festivals/views/ecran_festivals.dart';
import 'package:festivalmada/features/festivals/views/festival_detail_view.dart';
import 'package:festivalmada/features/festivals/views/modifier_festival_view.dart';
import 'package:festivalmada/features/programmes/views/ajouter_programme_view.dart';
import 'package:festivalmada/features/programmes/views/detail_programme_view.dart';
import 'package:festivalmada/features/programmes/views/liste_programmes_view.dart';
import 'package:festivalmada/features/programmes/views/modifier_programme_view.dart';
import 'package:festivalmada/features/profil/views/changer_mot_de_passe_view.dart';
import 'package:festivalmada/features/profil/views/ecran_profil.dart';
import 'package:festivalmada/features/profil/views/gestion_categories_view.dart';
import 'package:festivalmada/features/profil/views/gestion_regions_view.dart';
import 'package:festivalmada/features/profil/views/liste_utilisateurs_view.dart';
import 'package:festivalmada/features/profil/views/modifier_profil_view.dart';
import 'package:festivalmada/features/profil/views/tableau_de_bord_admin_view.dart';
import 'package:festivalmada/features/profil/views/tableau_de_bord_organisateur_view.dart';
import 'package:festivalmada/features/parametres/views/ecran_parametres.dart';
import 'package:festivalmada/features/profil/views/validation_festivals_view.dart';
import 'package:festivalmada/features/notifications/views/liste_notifications_view.dart';
import 'package:festivalmada/features/profil/views/validation_organisateurs_view.dart';
import 'package:festivalmada/shared/utils/enumerations.dart';
import 'package:festivalmada/shared/widgets/ecran_demarrage.dart';
import 'package:festivalmada/shared/widgets/navigation_principale.dart';

class ApplicationRoutes {
  ApplicationRoutes._();

  static const String demarrage = '/';
  static const String connexion = '/connexion';
  static const String inscription = '/inscription';
  static const String accueil = '/accueil';
  static const String festivals = '/festivals';
  static const String ajouterFestival = '/festivals/ajouter';
  static const String favoris = '/favoris';
  static const String profil = '/profil';

  static const String modifierProfil = '/profil/modifier';

  static const String parametres = '/profil/parametres';

  static const String changerMotDePasse = '/profil/changer-mot-de-passe';

  static const String tableauDeBordOrganisateur = '/profil/organisateur';

  static const String administration = '/profil/administration';

  static const String listeUtilisateurs =
      '/profil/administration/utilisateurs';

  static const String validationFestivals =
      '/profil/administration/validation-festivals';

  static const String gestionCategories =
      '/profil/administration/categories';

  static const String gestionRegions = '/profil/administration/regions';

  static const String validationOrganisateurs =
      '/profil/administration/validation-organisateurs';

  static const String notifications = '/notifications';

  static String detailFestival(int id) => '/festivals/$id';

  static String modifierFestival(int id) => '/festivals/$id/modifier';

  static String listeProgrammes(int idFestival) =>
      '/festivals/$idFestival/programmes';

  static String ajouterProgramme(int idFestival) =>
      '/festivals/$idFestival/programmes/ajouter';

  static String detailProgramme(int idFestival, int idProgramme) =>
      '/festivals/$idFestival/programmes/$idProgramme';

  static String modifierProgramme(int idFestival, int idProgramme) =>
      '/festivals/$idFestival/programmes/$idProgramme/modifier';

  static bool requiertAdministrateur(String chemin) {
    return chemin.startsWith(administration) ||
        chemin.startsWith(listeUtilisateurs) ||
        chemin.startsWith(validationFestivals) ||
        chemin.startsWith(validationOrganisateurs) ||
        chemin.startsWith(gestionCategories) ||
        chemin.startsWith(gestionRegions);
  }

  static bool requiertOrganisateurOuAdministrateur(String chemin) {
    if (chemin == ajouterFestival || chemin == tableauDeBordOrganisateur) {
      return true;
    }
    if (RegExp(r'^/festivals/\d+/modifier$').hasMatch(chemin)) {
      return true;
    }
    if (RegExp(r'^/festivals/\d+/programmes/ajouter$').hasMatch(chemin)) {
      return true;
    }
    if (RegExp(r'^/festivals/\d+/programmes/\d+/modifier$').hasMatch(chemin)) {
      return true;
    }
    return false;
  }

  static GoRouter creerRouteur(EtatAuthentification etatAuthentification) {
    return GoRouter(
      initialLocation: demarrage,
      refreshListenable: etatAuthentification,
      redirect: (context, state) {
        if (!etatAuthentification.initialise) {
          return null;
        }

        final chemin = state.matchedLocation;
        final estRouteAuth =
            chemin == connexion || chemin == inscription;
        final estRouteDemarrage = chemin == demarrage;

        if (estRouteDemarrage) {
          return null;
        }

        if (!etatAuthentification.connecte && !estRouteAuth) {
          return connexion;
        }

        if (etatAuthentification.connecte && estRouteAuth) {
          return accueil;
        }

        final utilisateur = etatAuthentification.utilisateur;
        final role = utilisateur?.role;

        if (requiertAdministrateur(chemin)) {
          if (role != RoleUtilisateur.administrateur) {
            return profil;
          }
        }

        if (requiertOrganisateurOuAdministrateur(chemin)) {
          if (role != RoleUtilisateur.organisateur &&
              role != RoleUtilisateur.administrateur) {
            return profil;
          }
        }

        return null;
      },
      routes: [
        GoRoute(
          path: demarrage,
          builder: (context, state) => EcranDemarrage(
            etatAuthentification: etatAuthentification,
          ),
        ),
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
        GoRoute(
          path: ajouterFestival,
          builder: (context, state) => AjouterFestivalView(
            etatAuthentification: etatAuthentification,
          ),
        ),
        GoRoute(
          path: notifications,
          builder: (context, state) => const ListeNotificationsView(),
        ),
        GoRoute(
          path: '/festivals/:id',
          builder: (context, state) {
            final id = int.parse(state.pathParameters['id']!);
            return FestivalDetailView(
              idFestival: id,
              etatAuthentification: etatAuthentification,
            );
          },
          routes: [
            GoRoute(
              path: 'modifier',
              builder: (context, state) {
                final id = int.parse(state.pathParameters['id']!);
                return ModifierFestivalView(
                  idFestival: id,
                  etatAuthentification: etatAuthentification,
                );
              },
            ),
            GoRoute(
              path: 'programmes',
              builder: (context, state) {
                final id = int.parse(state.pathParameters['id']!);
                return ListeProgrammesView(
                  idFestival: id,
                  etatAuthentification: etatAuthentification,
                );
              },
              routes: [
                GoRoute(
                  path: 'ajouter',
                  builder: (context, state) {
                    final id = int.parse(state.pathParameters['id']!);
                    return AjouterProgrammeView(
                      idFestival: id,
                      etatAuthentification: etatAuthentification,
                    );
                  },
                ),
                GoRoute(
                  path: ':programmeId',
                  builder: (context, state) {
                    final idFestival =
                        int.parse(state.pathParameters['id']!);
                    final idProgramme =
                        int.parse(state.pathParameters['programmeId']!);
                    return DetailProgrammeView(
                      idFestival: idFestival,
                      idProgramme: idProgramme,
                      etatAuthentification: etatAuthentification,
                    );
                  },
                  routes: [
                    GoRoute(
                      path: 'modifier',
                      builder: (context, state) {
                        final idFestival =
                            int.parse(state.pathParameters['id']!);
                        final idProgramme =
                            int.parse(state.pathParameters['programmeId']!);
                        return ModifierProgrammeView(
                          idFestival: idFestival,
                          idProgramme: idProgramme,
                          etatAuthentification: etatAuthentification,
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ],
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
                  builder: (context, state) => const EcranProfil(),
                  routes: [
                    GoRoute(
                      path: 'modifier',
                      builder: (context, state) => ModifierProfilView(
                        etatAuthentification: etatAuthentification,
                      ),
                    ),
                    GoRoute(
                      path: 'parametres',
                      builder: (context, state) => const EcranParametres(),
                    ),
                    GoRoute(
                      path: 'changer-mot-de-passe',
                      builder: (context, state) => ChangerMotDePasseView(
                        etatAuthentification: etatAuthentification,
                      ),
                    ),
                    GoRoute(
                      path: 'organisateur',
                      builder: (context, state) =>
                          TableauDeBordOrganisateurView(
                        etatAuthentification: etatAuthentification,
                      ),
                    ),
                    GoRoute(
                      path: 'administration',
                      builder: (context, state) => TableauDeBordAdminView(
                        etatAuthentification: etatAuthentification,
                      ),
                      routes: [
                        GoRoute(
                          path: 'utilisateurs',
                          builder: (context, state) =>
                              const ListeUtilisateursView(),
                        ),
                        GoRoute(
                          path: 'validation-festivals',
                          builder: (context, state) =>
                              const ValidationFestivalsView(),
                        ),
                        GoRoute(
                          path: 'validation-organisateurs',
                          builder: (context, state) =>
                              const ValidationOrganisateursView(),
                        ),
                        GoRoute(
                          path: 'categories',
                          builder: (context, state) =>
                              const GestionCategoriesView(),
                        ),
                        GoRoute(
                          path: 'regions',
                          builder: (context, state) =>
                              const GestionRegionsView(),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
