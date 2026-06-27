import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:festivalmada/features/authentification/services/etat_authentification.dart';
import 'package:festivalmada/features/favoris/controllers/controleur_favori.dart';
import 'package:festivalmada/features/favoris/widgets/bouton_favori_anime.dart';
import 'package:festivalmada/features/festivals/controllers/controleur_categorie.dart';
import 'package:festivalmada/features/festivals/controllers/controleur_festival.dart';
import 'package:festivalmada/features/festivals/controllers/controleur_region.dart';
import 'package:festivalmada/features/festivals/widgets/etat_erreur_festival.dart';
import 'package:festivalmada/features/festivals/widgets/utilitaires_festival.dart';
import 'package:festivalmada/shared/config/application_routes.dart';
import 'package:festivalmada/shared/models/festival.dart';
import 'package:festivalmada/shared/utils/enumerations.dart';
import 'package:festivalmada/shared/utils/messages_flottants.dart';
import 'package:festivalmada/shared/widgets/indicateur_chargement.dart';

class FestivalDetailView extends StatefulWidget {
  const FestivalDetailView({
    super.key,
    required this.idFestival,
    required this.etatAuthentification,
  });

  final int idFestival;
  final EtatAuthentification etatAuthentification;

  @override
  State<FestivalDetailView> createState() => _FestivalDetailViewState();
}

class _FestivalDetailViewState extends State<FestivalDetailView> {
  final ControleurFestival _controleurFestival = ControleurFestival();
  final ControleurRegion _controleurRegion = ControleurRegion();
  final ControleurCategorie _controleurCategorie = ControleurCategorie();
  final ControleurFavori _controleurFavori = ControleurFavori();

  bool _chargement = true;
  bool _suppression = false;
  bool _chargementFavori = true;
  bool _estFavori = false;
  String? _messageErreur;
  Festival? _festival;
  String _nomRegion = '';
  String _nomCategorie = '';

  bool get _peutModifier {
    final utilisateur = widget.etatAuthentification.utilisateur;
    final festival = _festival;
    if (utilisateur == null || festival == null || utilisateur.id == null) {
      return false;
    }
    if (utilisateur.role == RoleUtilisateur.administrateur) {
      return true;
    }
    return utilisateur.role == RoleUtilisateur.organisateur &&
        festival.idOrganisateur == utilisateur.id;
  }

  @override
  void initState() {
    super.initState();
    _chargerDonnees();
  }

  Future<void> _chargerDonnees() async {
    setState(() {
      _chargement = true;
      _chargementFavori = true;
      _messageErreur = null;
    });

    try {
      final festival = await _controleurFestival.obtenirParId(widget.idFestival);
      if (festival == null) {
        throw ArgumentError('Festival introuvable.');
      }

      final region = await _controleurRegion.obtenirParId(festival.idRegion);
      final categorie =
          await _controleurCategorie.obtenirParId(festival.idCategorie);

      final utilisateur = widget.etatAuthentification.utilisateur;
      var estFavori = false;
      if (utilisateur?.id != null) {
        estFavori = await _controleurFavori.estFavori(
          idUtilisateur: utilisateur!.id!,
          idFestival: widget.idFestival,
        );
      }

      if (!mounted) {
        return;
      }

      setState(() {
        _festival = festival;
        _nomRegion = region?.nom ?? '';
        _nomCategorie = categorie?.nom ?? '';
        _estFavori = estFavori;
        _chargementFavori = false;
      });
    } catch (erreur) {
      if (!mounted) {
        return;
      }
      setState(() {
        _messageErreur = erreur.toString();
      });
    } finally {
      if (mounted) {
        setState(() => _chargement = false);
      }
    }
  }

  Future<void> _supprimerFestival() async {
    final utilisateur = widget.etatAuthentification.utilisateur;
    if (utilisateur?.id == null) {
      return;
    }

    final confirmer = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Supprimer le festival'),
          content: const Text(
            'Cette action est définitive. Voulez-vous supprimer ce festival ?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Annuler'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Supprimer'),
            ),
          ],
        );
      },
    );

    if (confirmer != true || !mounted) {
      return;
    }

    setState(() => _suppression = true);

    try {
      await _controleurFestival.supprimer(
        widget.idFestival,
        utilisateur!.id!,
      );
      if (!mounted) {
        return;
      }
      MessagesFlottants.afficherSucces(context, 'Festival supprimé.');
      context.go(ApplicationRoutes.festivals);
    } on ArgumentError catch (erreur) {
      _afficherMessage(erreur.message ?? 'Suppression impossible.');
    } finally {
      if (mounted) {
        setState(() => _suppression = false);
      }
    }
  }

  void _afficherMessage(String message) {
    MessagesFlottants.afficherErreur(context, message);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final festival = _festival;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Détail du festival'),
        actions: [
          if (widget.etatAuthentification.utilisateur?.id != null &&
              festival != null)
            BoutonFavoriAnime(
              idFestival: festival.id!,
              idUtilisateur:
                  widget.etatAuthentification.utilisateur!.id!,
              estFavoriInitial: _estFavori,
              chargementInitial: _chargementFavori,
              afficherFond: false,
              onChanged: (estFavori) {
                setState(() => _estFavori = estFavori);
              },
            ),
          if (_peutModifier && festival != null)
            IconButton(
              onPressed: _suppression
                  ? null
                  : () async {
                      await context.push(
                        ApplicationRoutes.modifierFestival(festival.id!),
                      );
                      if (mounted) {
                        await _chargerDonnees();
                      }
                    },
              icon: const Icon(Icons.edit_outlined),
              tooltip: 'Modifier',
            ),
        ],
      ),
      body: _construireCorps(theme, colorScheme),
      bottomNavigationBar: _peutModifier && festival != null
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: FilledButton.tonalIcon(
                  onPressed: _suppression ? null : _supprimerFestival,
                  icon: _suppression
                          ? const IndicateurChargement.compact()
                      : const Icon(Icons.delete_outline_rounded),
                  label: const Text('Supprimer le festival'),
                  style: FilledButton.styleFrom(
                    foregroundColor: colorScheme.error,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            )
          : null,
    );
  }

  Widget _construireCorps(ThemeData theme, ColorScheme colorScheme) {
    if (_chargement) {
      return const IndicateurChargement();
    }

    if (_messageErreur != null) {
      return EtatErreurFestival(
        message: _messageErreur!,
        onReessayer: _chargerDonnees,
      );
    }

    final festival = _festival!;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        AspectRatio(
          aspectRatio: 16 / 9,
          child: Hero(
            tag: 'festival_image_${festival.id}',
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: LinearGradient(
                  colors: [colorScheme.primary, colorScheme.secondary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Center(
                child: Icon(
                  Icons.celebration_rounded,
                  size: 64,
                  color: Colors.white.withValues(alpha: 0.9),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          festival.nom,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            letterSpacing: -0.4,
          ),
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 12),
        Chip(
          label: Text(UtilitairesFestival.libelleStatut(festival.statut)),
          backgroundColor: colorScheme.secondaryContainer,
          side: BorderSide.none,
        ),
        const SizedBox(height: 20),
        _LigneDetail(
          icone: Icons.location_on_outlined,
          titre: 'Région',
          valeur: _nomRegion,
        ),
        const SizedBox(height: 12),
        _LigneDetail(
          icone: Icons.place_outlined,
          titre: 'Lieu',
          valeur: festival.lieu,
        ),
        const SizedBox(height: 12),
        _LigneDetail(
          icone: Icons.calendar_today_outlined,
          titre: 'Période',
          valeur: UtilitairesFestival.formaterPeriode(
            festival.dateDebut,
            festival.dateFin,
          ),
        ),
        const SizedBox(height: 12),
        _LigneDetail(
          icone: Icons.category_outlined,
          titre: 'Catégorie',
          valeur: _nomCategorie,
        ),
        const SizedBox(height: 24),
        Text(
          'Description',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          festival.description?.trim().isNotEmpty == true
              ? festival.description!.trim()
              : 'Aucune description disponible.',
          style: theme.textTheme.bodyLarge?.copyWith(
            color: colorScheme.onSurfaceVariant,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 28),
        Card(
          elevation: 1,
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.event_note_rounded,
                color: colorScheme.onPrimaryContainer,
              ),
            ),
            title: const Text(
              'Programme du festival',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: const Text('Consulter le planning des activités'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () {
              context.push(ApplicationRoutes.listeProgrammes(festival.id!));
            },
          ),
        ),
      ],
    );
  }
}

class _LigneDetail extends StatelessWidget {
  const _LigneDetail({
    required this.icone,
    required this.titre,
    required this.valeur,
  });

  final IconData icone;
  final String titre;
  final String valeur;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icone,
          size: 20,
          color: theme.colorScheme.primary,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                titre,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                valeur,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
