import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:festivalmada/features/authentification/services/etat_authentification.dart';
import 'package:festivalmada/features/profil/controllers/controleur_profil.dart';
import 'package:festivalmada/features/profil/services/donnees_profil.dart';
import 'package:festivalmada/shared/utils/gestion_erreurs.dart';
import 'package:festivalmada/shared/widgets/etat_erreur.dart';
import 'package:festivalmada/features/profil/widgets/section_actions.dart';
import 'package:festivalmada/shared/config/application_routes.dart';
import 'package:festivalmada/shared/widgets/indicateur_chargement.dart';

class TableauDeBordAdminView extends StatefulWidget {
  const TableauDeBordAdminView({
    super.key,
    required this.etatAuthentification,
  });

  final EtatAuthentification etatAuthentification;

  @override
  State<TableauDeBordAdminView> createState() =>
      _TableauDeBordAdminViewState();
}

class _TableauDeBordAdminViewState extends State<TableauDeBordAdminView> {
  final ControleurProfil _controleurProfil = ControleurProfil();

  bool _chargement = true;
  String? _messageErreur;
  DonneesProfil? _donnees;

  @override
  void initState() {
    super.initState();
    _chargerDonnees();
  }

  Future<void> _chargerDonnees() async {
    final idUtilisateur = widget.etatAuthentification.utilisateur?.id;
    if (idUtilisateur == null) {
      return;
    }

    setState(() {
      _chargement = true;
      _messageErreur = null;
    });

    try {
      final donnees = await _controleurProfil.obtenirProfil(
        idUtilisateur: idUtilisateur,
        idUtilisateurCourant: idUtilisateur,
      );
      if (!mounted) {
        return;
      }
      setState(() => _donnees = donnees);
    } catch (erreur) {
      if (!mounted) {
        return;
      }
      setState(
        () => _messageErreur = GestionErreurs.messageUtilisateur(erreur),
      );
    } finally {
      if (mounted) {
        setState(() => _chargement = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final donnees = _donnees;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Administration'),
      ),
      body: _chargement
          ? const IndicateurChargement()
          : _messageErreur != null
              ? EtatErreur(
                  message: _messageErreur!,
                  onReessayer: _chargerDonnees,
                )
              : donnees == null
                  ? const SizedBox.shrink()
                  : RefreshIndicator(
                      onRefresh: _chargerDonnees,
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(16),
                        children: [
                          SectionActions(
                            donnees: donnees,
                            titre: 'Gestion de la plateforme',
                            actions: [
                              ActionProfil(
                                icone: Icons.people_outline_rounded,
                                titre: 'Utilisateurs',
                                sousTitre:
                                    '${donnees.statistiques.nombreUtilisateurs} comptes inscrits',
                                onAppuyer: () => context.push(
                                  ApplicationRoutes.listeUtilisateurs,
                                ),
                              ),
                              ActionProfil(
                                icone: Icons.rule_outlined,
                                titre: 'Validation des festivals',
                                sousTitre:
                                    '${donnees.statistiques.nombreFestivalsAValider} en attente',
                                onAppuyer: () => context.push(
                                  ApplicationRoutes.validationFestivals,
                                ),
                              ),
                              ActionProfil(
                                icone: Icons.badge_outlined,
                                titre: 'Validation des organisateurs',
                                sousTitre:
                                    '${donnees.statistiques.nombreDemandesOrganisateurEnAttente} en attente',
                                onAppuyer: () => context.push(
                                  ApplicationRoutes.validationOrganisateurs,
                                ),
                              ),
                              ActionProfil(
                                icone: Icons.category_outlined,
                                titre: 'Catégories',
                                sousTitre: 'Consulter les catégories',
                                onAppuyer: () => context.push(
                                  ApplicationRoutes.gestionCategories,
                                ),
                              ),
                              ActionProfil(
                                icone: Icons.map_outlined,
                                titre: 'Régions',
                                sousTitre: 'Consulter les régions',
                                onAppuyer: () => context.push(
                                  ApplicationRoutes.gestionRegions,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
    );
  }
}
