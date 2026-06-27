import 'package:flutter/material.dart';

import 'package:festivalmada/features/profil/services/donnees_profil.dart';
import 'package:festivalmada/features/profil/widgets/utilitaires_profil.dart';

class SectionInformations extends StatelessWidget {
  const SectionInformations({
    super.key,
    required this.donnees,
  });

  final DonneesProfil donnees;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final utilisateur = donnees.utilisateur;
    final statistiques = donnees.statistiques;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Informations personnelles',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Card(
          elevation: 0,
          color: theme.colorScheme.surfaceContainerHighest.withValues(
            alpha: 0.45,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _LigneInformation(
                  icone: Icons.person_outline_rounded,
                  titre: 'Nom complet',
                  valeur: '${utilisateur.prenom} ${utilisateur.nom}',
                ),
                const Divider(height: 24),
                _LigneInformation(
                  icone: Icons.email_outlined,
                  titre: 'Email',
                  valeur: utilisateur.email,
                ),
                const Divider(height: 24),
                _LigneInformation(
                  icone: Icons.calendar_today_outlined,
                  titre: 'Membre depuis',
                  valeur: UtilitairesProfil.formaterDate(
                    utilisateur.dateCreation,
                  ),
                ),
                const Divider(height: 24),
                _LigneInformation(
                  icone: Icons.favorite_outline_rounded,
                  titre: 'Favoris',
                  valeur: '${statistiques.nombreFavoris}',
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _LigneInformation extends StatelessWidget {
  const _LigneInformation({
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
        Icon(icone, size: 20, color: theme.colorScheme.primary),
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
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
