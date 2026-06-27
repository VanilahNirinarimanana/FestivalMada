import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:festivalmada/features/authentification/services/etat_authentification.dart';
import 'package:festivalmada/features/festivals/controllers/controleur_festival.dart';
import 'package:festivalmada/features/programmes/controllers/controleur_programme.dart';
import 'package:festivalmada/features/programmes/widgets/etat_erreur_programme.dart';
import 'package:festivalmada/features/programmes/widgets/utilitaires_programme.dart';
import 'package:festivalmada/shared/config/application_routes.dart';
import 'package:festivalmada/shared/models/festival.dart';
import 'package:festivalmada/shared/models/programme.dart';
import 'package:festivalmada/shared/utils/enumerations.dart';

class DetailProgrammeView extends StatefulWidget {
  const DetailProgrammeView({
    super.key,
    required this.idFestival,
    required this.idProgramme,
    required this.etatAuthentification,
  });

  final int idFestival;
  final int idProgramme;
  final EtatAuthentification etatAuthentification;

  @override
  State<DetailProgrammeView> createState() => _DetailProgrammeViewState();
}

class _DetailProgrammeViewState extends State<DetailProgrammeView> {
  final ControleurProgramme _controleurProgramme = ControleurProgramme();
  final ControleurFestival _controleurFestival = ControleurFestival();

  bool _chargement = true;
  bool _suppression = false;
  String? _messageErreur;
  Programme? _programme;
  Festival? _festival;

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
      _messageErreur = null;
    });

    try {
      final programme =
          await _controleurProgramme.obtenirParId(widget.idProgramme);
      if (programme == null) {
        throw ArgumentError('Programme introuvable.');
      }

      final festival =
          await _controleurFestival.obtenirParId(widget.idFestival);
      if (festival == null) {
        throw ArgumentError('Festival introuvable.');
      }

      if (!mounted) {
        return;
      }

      setState(() {
        _programme = programme;
        _festival = festival;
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

  Future<void> _supprimerProgramme() async {
    final utilisateur = widget.etatAuthentification.utilisateur;
    if (utilisateur?.id == null) {
      return;
    }

    final confirmer = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Supprimer l\'activité'),
          content: const Text(
            'Cette action est définitive. Voulez-vous supprimer cette activité du programme ?',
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
      await _controleurProgramme.supprimer(
        widget.idProgramme,
        utilisateur!.id!,
      );
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Activité supprimée.')),
      );
      context.go(ApplicationRoutes.listeProgrammes(widget.idFestival));
    } on ArgumentError catch (erreur) {
      _afficherMessage(erreur.message ?? 'Suppression impossible.');
    } finally {
      if (mounted) {
        setState(() => _suppression = false);
      }
    }
  }

  void _afficherMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final programme = _programme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Détail de l\'activité'),
        actions: [
          if (_peutModifier && programme != null)
            IconButton(
              onPressed: _suppression
                  ? null
                  : () async {
                      await context.push(
                        ApplicationRoutes.modifierProgramme(
                          widget.idFestival,
                          programme.id!,
                        ),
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
      bottomNavigationBar: _peutModifier && programme != null
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: FilledButton.tonalIcon(
                  onPressed: _suppression ? null : _supprimerProgramme,
                  icon: _suppression
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.delete_outline_rounded),
                  label: const Text('Supprimer l\'activité'),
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
      return const Center(child: CircularProgressIndicator());
    }

    if (_messageErreur != null) {
      return EtatErreurProgramme(
        message: _messageErreur!,
        onReessayer: _chargerDonnees,
      );
    }

    final programme = _programme!;
    final festival = _festival!;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        Card(
          elevation: 2,
          shadowColor: colorScheme.shadow.withValues(alpha: 0.12),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        Icons.event_available_rounded,
                        color: colorScheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            programme.titre,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              letterSpacing: -0.4,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            festival.nom,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _LigneDetail(
                  icone: Icons.schedule_rounded,
                  titre: 'Horaires',
                  valeur: UtilitairesProgramme.formaterPlageComplete(
                    programme.heureDebut,
                    programme.heureFin,
                  ),
                ),
                const SizedBox(height: 12),
                _LigneDetail(
                  icone: Icons.timelapse_rounded,
                  titre: 'Durée',
                  valeur: UtilitairesProgramme.formaterDuree(
                    programme.heureDebut,
                    programme.heureFin,
                  ),
                ),
              ],
            ),
          ),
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
          programme.description?.trim().isNotEmpty == true
              ? programme.description!.trim()
              : 'Aucune description disponible.',
          style: theme.textTheme.bodyLarge?.copyWith(
            color: colorScheme.onSurfaceVariant,
            height: 1.5,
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
              ),
            ],
          ),
        ),
      ],
    );
  }
}
