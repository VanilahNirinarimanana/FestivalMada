import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:festivalmada/features/authentification/services/etat_authentification.dart';
import 'package:festivalmada/features/festivals/widgets/utilitaires_festival.dart';
import 'package:festivalmada/features/profil/controllers/controleur_profil.dart';
import 'package:festivalmada/shared/utils/gestion_erreurs.dart';
import 'package:festivalmada/shared/widgets/etat_erreur.dart';
import 'package:festivalmada/shared/config/application_routes.dart';
import 'package:festivalmada/shared/models/festival.dart';
import 'package:festivalmada/shared/widgets/etat_vide.dart';
import 'package:festivalmada/shared/widgets/indicateur_chargement.dart';

class TableauDeBordOrganisateurView extends StatefulWidget {
  const TableauDeBordOrganisateurView({
    super.key,
    required this.etatAuthentification,
  });

  final EtatAuthentification etatAuthentification;

  @override
  State<TableauDeBordOrganisateurView> createState() =>
      _TableauDeBordOrganisateurViewState();
}

class _TableauDeBordOrganisateurViewState
    extends State<TableauDeBordOrganisateurView> {
  final ControleurProfil _controleurProfil = ControleurProfil();

  bool _chargement = true;
  String? _messageErreur;
  List<Festival> _festivals = [];

  @override
  void initState() {
    super.initState();
    _chargerDonnees();
  }

  Future<void> _chargerDonnees() async {
    final idUtilisateur = widget.etatAuthentification.utilisateur?.id;
    if (idUtilisateur == null) {
      if (mounted) {
        setState(() {
          _chargement = false;
          _messageErreur = 'Session expirée. Reconnectez-vous.';
        });
      }
      return;
    }

    setState(() {
      _chargement = true;
      _messageErreur = null;
    });

    try {
      final festivals = await _controleurProfil.listerFestivalsOrganisateur(
        idOrganisateur: idUtilisateur,
        idUtilisateurCourant: idUtilisateur,
      );

      if (!mounted) {
        return;
      }

      setState(() => _festivals = festivals);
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tableau de bord organisateur'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(ApplicationRoutes.ajouterFestival),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Nouveau festival'),
      ),
      body: _construireCorps(),
    );
  }

  Widget _construireCorps() {
    if (_chargement) {
      return const IndicateurChargement();
    }

    if (_messageErreur != null) {
      return EtatErreur(
        message: _messageErreur!,
        onReessayer: _chargerDonnees,
      );
    }

    if (_festivals.isEmpty) {
      return EtatVide(
        centrer: true,
        titre: 'Aucun festival créé',
        message:
            'Commencez par publier votre premier festival pour le partager avec la communauté.',
        icone: Icons.add_location_alt_outlined,
        libelleAction: 'Créer un festival',
        onAction: () => context.push(ApplicationRoutes.ajouterFestival),
      );
    }

    return RefreshIndicator(
      onRefresh: _chargerDonnees,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
        itemCount: _festivals.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final festival = _festivals[index];
          return Card(
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              title: Text(
                festival.nom,
                style: const TextStyle(fontWeight: FontWeight.w600),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text(
                UtilitairesFestival.formaterPeriode(
                  festival.dateDebut,
                  festival.dateFin,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              isThreeLine: true,
              trailing: Chip(
                label: Text(
                  UtilitairesFestival.libelleStatut(festival.statut),
                ),
                visualDensity: VisualDensity.compact,
              ),
              onTap: festival.id == null
                  ? null
                  : () => context.push(
                        ApplicationRoutes.detailFestival(festival.id!),
                      ),
            ),
          );
        },
      ),
    );
  }
}
