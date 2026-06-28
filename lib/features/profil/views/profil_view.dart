import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:festivalmada/features/authentification/services/etat_authentification.dart';
import 'package:festivalmada/main.dart';
import 'package:festivalmada/features/profil/controllers/controleur_profil.dart';
import 'package:festivalmada/features/profil/services/donnees_profil.dart';
import 'package:festivalmada/features/profil/widgets/carte_profil.dart';
import 'package:festivalmada/shared/widgets/etat_erreur.dart';
import 'package:festivalmada/features/profil/widgets/section_actions.dart';
import 'package:festivalmada/features/profil/widgets/section_informations.dart';
import 'package:festivalmada/features/notifications/widgets/bouton_notifications.dart';
import 'package:festivalmada/shared/config/application_routes.dart';
import 'package:festivalmada/shared/utils/gestion_erreurs.dart';
import 'package:festivalmada/shared/utils/messages_flottants.dart';
import 'package:festivalmada/shared/widgets/indicateur_chargement.dart';
import 'package:festivalmada/shared/utils/enumerations.dart';

class ProfilView extends StatefulWidget {
  const ProfilView({
    super.key,
    required this.etatAuthentification,
  });

  final EtatAuthentification etatAuthentification;

  @override
  State<ProfilView> createState() => _ProfilViewState();
}

class _ProfilViewState extends State<ProfilView> {
  final ControleurProfil _controleurProfil = ControleurProfil();

  bool _chargement = true;
  String? _messageErreur;
  DonneesProfil? _donnees;

  @override
  void initState() {
    super.initState();
    _chargerProfil();
  }

  Future<void> _chargerProfil() async {
    final idUtilisateur = widget.etatAuthentification.utilisateur?.id;
    if (idUtilisateur == null) {
      if (mounted) {
        setState(() {
          _chargement = false;
          _messageErreur = 'Aucun utilisateur connecté.';
        });
      }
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

      widget.etatAuthentification.definirUtilisateurConnecte(donnees.utilisateur);
      setState(() => _donnees = donnees);
    } catch (erreur) {
      if (!mounted) {
        return;
      }
      setState(() {
        _messageErreur = GestionErreurs.messageUtilisateur(erreur);
      });
    } finally {
      if (mounted) {
        setState(() => _chargement = false);
      }
    }
  }

  Future<void> _deconnecter() async {
    await widget.etatAuthentification.controleur.deconnexion();
    widget.etatAuthentification.definirDeconnecte();
    etatNotificationsApplication.reinitialiser();
    if (mounted) {
      context.go(ApplicationRoutes.connexion);
    }
  }

  Future<void> _supprimerCompte() async {
    final motDePasse = await showDialog<String>(
      context: context,
      builder: (context) => const _DialogueSuppressionCompte(),
    );

    if (motDePasse == null || !mounted) {
      return;
    }

    final idUtilisateur = widget.etatAuthentification.utilisateur?.id;
    if (idUtilisateur == null) {
      return;
    }

    try {
      await _controleurProfil.supprimerCompte(
        idUtilisateur: idUtilisateur,
        idUtilisateurCourant: idUtilisateur,
        motDePasse: motDePasse,
      );

      await widget.etatAuthentification.controleur.deconnexion();
      widget.etatAuthentification.definirDeconnecte();
      etatNotificationsApplication.reinitialiser();

      if (!mounted) {
        return;
      }

      MessagesFlottants.afficherSucces(context, 'Compte supprimé.');
      context.go(ApplicationRoutes.connexion);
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

  List<ActionProfil> _construireActions(DonneesProfil donnees) {
    final utilisateur = donnees.utilisateur;
    final role = utilisateur.role;
    final actions = <ActionProfil>[
      ActionProfil(
        icone: Icons.edit_outlined,
        titre: 'Modifier le profil',
        sousTitre: 'Nom, prénom, email et photo',
        onAppuyer: () async {
          await context.push(ApplicationRoutes.modifierProfil);
          if (mounted) {
            await _chargerProfil();
          }
        },
      ),
      ActionProfil(
        icone: Icons.lock_outline_rounded,
        titre: 'Changer le mot de passe',
        sousTitre: 'Sécurisez votre compte',
        onAppuyer: () => context.push(ApplicationRoutes.changerMotDePasse),
      ),
      ActionProfil(
        icone: Icons.favorite_outline_rounded,
        titre: 'Mes favoris',
        sousTitre: 'Retrouvez vos festivals enregistrés',
        onAppuyer: () => context.go(ApplicationRoutes.favoris),
      ),
      ActionProfil(
        icone: Icons.settings_outlined,
        titre: 'Paramètres',
        sousTitre: 'Apparence, langue et notifications',
        onAppuyer: () => context.push(ApplicationRoutes.parametres),
      ),
    ];

    if (utilisateur.estOrganisateurEffectif) {
      actions.insertAll(
        2,
        [
          ActionProfil(
            icone: Icons.dashboard_outlined,
            titre: 'Tableau de bord organisateur',
            sousTitre: 'Vue d\'ensemble de vos festivals',
            onAppuyer: () => context.push(
              ApplicationRoutes.tableauDeBordOrganisateur,
            ),
          ),
          ActionProfil(
            icone: Icons.celebration_outlined,
            titre: 'Mes festivals',
            sousTitre: 'Gérer vos événements publiés',
            onAppuyer: () => context.go(ApplicationRoutes.festivals),
          ),
        ],
      );
    }

    if (role == RoleUtilisateur.administrateur) {
      actions.insertAll(
        4,
        [
          ActionProfil(
            icone: Icons.admin_panel_settings_outlined,
            titre: 'Administration',
            sousTitre: 'Tableau de bord administrateur',
            onAppuyer: () => context.push(ApplicationRoutes.administration),
          ),
          ActionProfil(
            icone: Icons.people_outline_rounded,
            titre: 'Utilisateurs',
            sousTitre: 'Consulter les comptes inscrits',
            onAppuyer: () => context.push(ApplicationRoutes.listeUtilisateurs),
          ),
          ActionProfil(
            icone: Icons.rule_outlined,
            titre: 'Validation des festivals',
            sousTitre: 'Approuver ou refuser les soumissions',
            onAppuyer: () => context.push(ApplicationRoutes.validationFestivals),
          ),
          ActionProfil(
            icone: Icons.badge_outlined,
            titre: 'Validation des organisateurs',
            sousTitre: 'Approuver les demandes d\'accès organisateur',
            onAppuyer: () =>
                context.push(ApplicationRoutes.validationOrganisateurs),
          ),
          ActionProfil(
            icone: Icons.category_outlined,
            titre: 'Catégories',
            sousTitre: 'Gérer les catégories de festivals',
            onAppuyer: () => context.push(ApplicationRoutes.gestionCategories),
          ),
          ActionProfil(
            icone: Icons.map_outlined,
            titre: 'Régions',
            sousTitre: 'Gérer les régions de Madagascar',
            onAppuyer: () => context.push(ApplicationRoutes.gestionRegions),
          ),
        ],
      );
    }

    actions.add(
      ActionProfil(
        icone: Icons.logout_rounded,
        titre: 'Se déconnecter',
        sousTitre: 'Quitter votre session',
        onAppuyer: _deconnecter,
        couleur: Theme.of(context).colorScheme.error,
      ),
    );

    return actions;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),
        actions: const [
          BoutonNotifications(),
          SizedBox(width: 8),
        ],
      ),
      body: _construireCorps(),
      bottomNavigationBar: _donnees != null
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: OutlinedButton.icon(
                  onPressed: _supprimerCompte,
                  icon: const Icon(Icons.delete_outline_rounded),
                  label: const Text('Supprimer mon compte'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: colorScheme.error,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            )
          : null,
    );
  }

  Widget _construireCorps() {
    if (_chargement) {
      return const IndicateurChargement();
    }

    if (_messageErreur != null) {
      return EtatErreur(
        message: _messageErreur!,
        onReessayer: _chargerProfil,
      );
    }

    final donnees = _donnees!;

    return RefreshIndicator(
      onRefresh: _chargerProfil,
      child: LayoutBuilder(
        builder: (context, contraintes) {
          final largeurMax = contraintes.maxWidth > 720 ? 720.0 : null;

          final contenu = ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              if (donnees.utilisateur.aDemandeOrganisateurEnAttente)
                Card(
                  color: Theme.of(context)
                      .colorScheme
                      .tertiaryContainer
                      .withValues(alpha: 0.5),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(
                          Icons.hourglass_top_outlined,
                          color: Theme.of(context).colorScheme.tertiary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Votre demande d\'accès organisateur est en attente '
                            'de validation par un administrateur.',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              if (donnees.utilisateur.aDemandeOrganisateurEnAttente)
                const SizedBox(height: 16),
              CarteProfil(
                donnees: donnees,
                onModifierPhoto: () async {
                  await context.push(ApplicationRoutes.modifierProfil);
                  if (mounted) {
                    await _chargerProfil();
                  }
                },
              ),
              const SizedBox(height: 24),
              SectionInformations(donnees: donnees),
              const SizedBox(height: 24),
              SectionActions(
                donnees: donnees,
                actions: _construireActions(donnees),
              ),
            ],
          );

          if (largeurMax != null) {
            return Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: largeurMax),
                child: contenu,
              ),
            );
          }

          return contenu;
        },
      ),
    );
  }
}

class _DialogueSuppressionCompte extends StatefulWidget {
  const _DialogueSuppressionCompte();

  @override
  State<_DialogueSuppressionCompte> createState() =>
      _DialogueSuppressionCompteState();
}

class _DialogueSuppressionCompteState extends State<_DialogueSuppressionCompte> {
  final _controleurMotDePasse = TextEditingController();
  String? _erreurValidation;

  @override
  void dispose() {
    _controleurMotDePasse.dispose();
    super.dispose();
  }

  void _confirmer() {
    final motDePasse = _controleurMotDePasse.text;
    if (motDePasse.trim().isEmpty) {
      setState(() => _erreurValidation = 'Le mot de passe est obligatoire.');
      return;
    }
    Navigator.of(context).pop(motDePasse);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Supprimer le compte'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Cette action est définitive. Saisissez votre mot de passe pour confirmer.',
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _controleurMotDePasse,
              obscureText: true,
              autofocus: true,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _confirmer(),
              decoration: InputDecoration(
                labelText: 'Mot de passe',
                prefixIcon: const Icon(Icons.lock_outline),
                errorText: _erreurValidation,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Annuler'),
        ),
        FilledButton(
          onPressed: _confirmer,
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
          child: const Text('Supprimer'),
        ),
      ],
    );
  }
}
