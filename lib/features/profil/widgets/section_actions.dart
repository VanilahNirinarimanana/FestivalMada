import 'package:flutter/material.dart';

import 'package:festivalmada/features/profil/services/donnees_profil.dart';
import 'package:festivalmada/shared/utils/enumerations.dart';

class ActionProfil {
  const ActionProfil({
    required this.icone,
    required this.titre,
    required this.sousTitre,
    required this.onAppuyer,
    this.couleur,
  });

  final IconData icone;
  final String titre;
  final String sousTitre;
  final VoidCallback onAppuyer;
  final Color? couleur;
}

class SectionActions extends StatelessWidget {
  const SectionActions({
    super.key,
    required this.donnees,
    required this.actions,
    this.titre = 'Actions',
  });

  final DonneesProfil donnees;
  final List<ActionProfil> actions;
  final String titre;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final role = donnees.utilisateur.role;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          titre,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        if (role == RoleUtilisateur.organisateur ||
            role == RoleUtilisateur.administrateur) ...[
          const SizedBox(height: 12),
          _GrilleStatistiques(donnees: donnees),
        ],
        const SizedBox(height: 12),
        ...actions.map(
          (action) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _CarteAction(action: action),
          ),
        ),
      ],
    );
  }
}

class _GrilleStatistiques extends StatelessWidget {
  const _GrilleStatistiques({required this.donnees});

  final DonneesProfil donnees;

  @override
  Widget build(BuildContext context) {
    final statistiques = donnees.statistiques;
    final role = donnees.utilisateur.role;
    final tuiles = <Widget>[
      _TuileStatistique(
        icone: Icons.celebration_outlined,
        libelle: 'Festivals',
        valeur: '${statistiques.nombreFestivals}',
      ),
      _TuileStatistique(
        icone: Icons.pending_outlined,
        libelle: 'En attente',
        valeur: '${statistiques.nombreFestivalsEnAttente}',
      ),
      _TuileStatistique(
        icone: Icons.verified_outlined,
        libelle: 'Validés',
        valeur: '${statistiques.nombreFestivalsValides}',
      ),
    ];

    if (role == RoleUtilisateur.administrateur) {
      tuiles.addAll([
        _TuileStatistique(
          icone: Icons.people_outline_rounded,
          libelle: 'Utilisateurs',
          valeur: '${statistiques.nombreUtilisateurs}',
        ),
        _TuileStatistique(
          icone: Icons.rule_outlined,
          libelle: 'À valider',
          valeur: '${statistiques.nombreFestivalsAValider}',
        ),
        _TuileStatistique(
          icone: Icons.event_outlined,
          libelle: 'Total festivals',
          valeur: '${statistiques.nombreFestivalsTotal}',
        ),
      ]);
    }

    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 0.88,
      children: tuiles,
    );
  }
}

class _TuileStatistique extends StatelessWidget {
  const _TuileStatistique({
    required this.icone,
    required this.libelle,
    required this.valeur,
  });

  final IconData icone;
  final String libelle;
  final String valeur;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      elevation: 0,
      color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icone, size: 18, color: colorScheme.primary),
            const SizedBox(height: 4),
            Text(
              valeur,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 2),
            Flexible(
              child: Text(
                libelle,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  height: 1.2,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CarteAction extends StatelessWidget {
  const _CarteAction({required this.action});

  final ActionProfil action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final couleur = action.couleur ?? colorScheme.primary;

    return Card(
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: InkWell(
        onTap: action.onAppuyer,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: couleur.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(action.icone, color: couleur, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      action.titre,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        height: 1.2,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      action.sousTitre,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        height: 1.25,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right_rounded,
                color: colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
