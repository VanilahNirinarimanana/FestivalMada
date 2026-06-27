import 'package:flutter/material.dart';

import 'package:festivalmada/features/profil/services/donnees_profil.dart';
import 'package:festivalmada/features/profil/widgets/utilitaires_profil.dart';
import 'package:festivalmada/shared/widgets/ligne_detail.dart';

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
                LigneDetail(
                  icone: Icons.person_outline_rounded,
                  titre: 'Nom complet',
                  valeur: '${utilisateur.prenom} ${utilisateur.nom}',
                  maxLines: 2,
                ),
                const Divider(height: 24),
                LigneDetail(
                  icone: Icons.email_outlined,
                  titre: 'Email',
                  valeur: utilisateur.email,
                  maxLines: 3,
                ),
                const Divider(height: 24),
                LigneDetail(
                  icone: Icons.calendar_today_outlined,
                  titre: 'Membre depuis',
                  valeur: UtilitairesProfil.formaterDate(
                    utilisateur.dateCreation,
                  ),
                ),
                const Divider(height: 24),
                LigneDetail(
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
