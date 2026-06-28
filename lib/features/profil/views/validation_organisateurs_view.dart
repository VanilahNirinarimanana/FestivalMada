import 'package:flutter/material.dart';

import 'package:festivalmada/features/profil/controllers/controleur_profil.dart';
import 'package:festivalmada/features/profil/widgets/utilitaires_profil.dart';
import 'package:festivalmada/main.dart';
import 'package:festivalmada/shared/models/utilisateur.dart';
import 'package:festivalmada/shared/utils/enumerations.dart';
import 'package:festivalmada/shared/utils/gestion_erreurs.dart';
import 'package:festivalmada/shared/utils/messages_flottants.dart';
import 'package:festivalmada/shared/widgets/etat_erreur.dart';
import 'package:festivalmada/shared/widgets/etat_vide.dart';
import 'package:festivalmada/shared/widgets/indicateur_chargement.dart';

class ValidationOrganisateursView extends StatefulWidget {
  const ValidationOrganisateursView({super.key});

  @override
  State<ValidationOrganisateursView> createState() =>
      _ValidationOrganisateursViewState();
}

class _ValidationOrganisateursViewState extends State<ValidationOrganisateursView> {
  final ControleurProfil _controleurProfil = ControleurProfil();

  bool _chargement = true;
  String? _messageErreur;
  List<Utilisateur> _demandes = [];

  @override
  void initState() {
    super.initState();
    _chargerDonnees();
  }

  Future<void> _chargerDonnees() async {
    setState(() {
      _chargement = true;
      _messageErreur = null;
    });

    try {
      final demandes = await _controleurProfil.listerDemandesOrganisateur(
        idUtilisateurCourant:
            etatAuthentificationApplication.utilisateur!.id!,
      );
      if (!mounted) {
        return;
      }
      setState(() => _demandes = demandes);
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

  Future<void> _approuver(Utilisateur utilisateur) async {
    if (utilisateur.id == null) {
      return;
    }

    try {
      await _controleurProfil.approuverDemandeOrganisateur(
        idUtilisateur: utilisateur.id!,
        idUtilisateurCourant:
            etatAuthentificationApplication.utilisateur!.id!,
      );
      if (mounted) {
        MessagesFlottants.afficherSucces(
          context,
          'Demande de ${utilisateur.prenom} ${utilisateur.nom} approuvée.',
        );
        await _chargerDonnees();
      }
    } on Object catch (erreur) {
      if (!mounted) {
        return;
      }
      MessagesFlottants.afficherErreur(
        context,
        GestionErreurs.messageUtilisateur(erreur),
      );
    }
  }

  Future<void> _refuser(Utilisateur utilisateur) async {
    if (utilisateur.id == null) {
      return;
    }

    final confirmer = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Refuser la demande'),
          content: Text(
            'Voulez-vous refuser la demande organisateur de '
            '${utilisateur.prenom} ${utilisateur.nom} ?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Annuler'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Refuser'),
            ),
          ],
        );
      },
    );

    if (confirmer != true || !mounted) {
      return;
    }

    try {
      await _controleurProfil.refuserDemandeOrganisateur(
        idUtilisateur: utilisateur.id!,
        idUtilisateurCourant:
            etatAuthentificationApplication.utilisateur!.id!,
      );
      if (mounted) {
        MessagesFlottants.afficherSucces(
          context,
          'Demande de ${utilisateur.prenom} ${utilisateur.nom} refusée.',
        );
        await _chargerDonnees();
      }
    } on Object catch (erreur) {
      if (!mounted) {
        return;
      }
      MessagesFlottants.afficherErreur(
        context,
        GestionErreurs.messageUtilisateur(erreur),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Validation des organisateurs'),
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

    if (_demandes.isEmpty) {
      return const EtatVide(
        centrer: true,
        titre: 'Aucune demande organisateur',
        message:
            'Les demandes d\'accès organisateur apparaîtront ici.',
        icone: Icons.badge_outlined,
      );
    }

    return RefreshIndicator(
      onRefresh: _chargerDonnees,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _demandes.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final utilisateur = _demandes[index];
          final enAttente = utilisateur.statutDemandeOrganisateur ==
              StatutDemandeOrganisateur.enAttente;

          return Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${utilisateur.prenom} ${utilisateur.nom}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  _LigneInfo(
                    icone: Icons.email_outlined,
                    texte: utilisateur.email,
                  ),
                  const SizedBox(height: 4),
                  _LigneInfo(
                    icone: Icons.calendar_today_outlined,
                    texte:
                        'Inscrit le ${UtilitairesProfil.formaterDate(utilisateur.dateCreation)}',
                  ),
                  const SizedBox(height: 4),
                  _LigneInfo(
                    icone: Icons.work_outline,
                    texte:
                        'Rôle demandé : ${UtilitairesProfil.libelleRole(utilisateur.roleDemande ?? RoleUtilisateur.organisateur)}',
                  ),
                  const SizedBox(height: 8),
                  Chip(
                    label: Text(
                      UtilitairesProfil.libelleStatutDemandeOrganisateur(
                        utilisateur.statutDemandeOrganisateur!,
                      ),
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
                  if (enAttente) ...[
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => _refuser(utilisateur),
                            child: const Text('Refuser'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton(
                            onPressed: () => _approuver(utilisateur),
                            child: const Text('Approuver'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _LigneInfo extends StatelessWidget {
  const _LigneInfo({
    required this.icone,
    required this.texte,
  });

  final IconData icone;
  final String texte;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icone,
          size: 16,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            texte,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      ],
    );
  }
}
