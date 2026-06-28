import 'package:flutter/material.dart';

import 'package:festivalmada/shared/models/festival.dart';
import 'package:festivalmada/shared/utils/enumerations.dart';
import 'package:festivalmada/shared/utils/formatage_dates.dart';
import 'package:festivalmada/features/festivals/widgets/utilitaires_festival.dart';
import 'package:festivalmada/shared/widgets/affichage_image_locale.dart';
import 'package:festivalmada/shared/widgets/ligne_info_compacte.dart';

class CarteFestival extends StatelessWidget {
  const CarteFestival({
    super.key,
    required this.festival,
    required this.nomRegion,
    required this.nomCategorie,
    this.nomOrganisateur = '',
    this.afficherStatut = false,
    this.onVoir,
  });

  final Festival festival;
  final String nomRegion;
  final String nomCategorie;
  final String nomOrganisateur;
  final bool afficherStatut;
  final VoidCallback? onVoir;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      elevation: 2,
      shadowColor: colorScheme.shadow.withValues(alpha: 0.12),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ImageFestival(festival: festival),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  festival.nom,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.3,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 10),
                LigneInfoCompacte(
                  icone: Icons.location_on_outlined,
                  texte: nomRegion.isNotEmpty ? nomRegion : festival.lieu,
                  maxLines: 1,
                ),
                const SizedBox(height: 6),
                LigneInfoCompacte(
                  icone: Icons.calendar_today_outlined,
                  texte: FormatageDates.formaterPeriode(
                    festival.dateDebut,
                    festival.dateFin,
                  ),
                  maxLines: 1,
                ),
                if (nomOrganisateur.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  LigneInfoCompacte(
                    icone: Icons.person_outline,
                    texte: 'Organisé par $nomOrganisateur',
                    maxLines: 1,
                  ),
                ],
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Chip(
                      label: Text(nomCategorie),
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      backgroundColor: colorScheme.secondaryContainer,
                      labelStyle: theme.textTheme.labelMedium?.copyWith(
                        color: colorScheme.onSecondaryContainer,
                        fontWeight: FontWeight.w600,
                      ),
                      side: BorderSide.none,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    if (afficherStatut)
                      Chip(
                        label: Text(
                          UtilitairesFestival.libelleStatut(festival.statut),
                        ),
                        visualDensity: VisualDensity.compact,
                        backgroundColor: festival.statut == StatutFestival.enAttente
                            ? colorScheme.tertiaryContainer
                            : colorScheme.errorContainer,
                        labelStyle: theme.textTheme.labelMedium?.copyWith(
                          color: festival.statut == StatutFestival.enAttente
                              ? colorScheme.onTertiaryContainer
                              : colorScheme.onErrorContainer,
                          fontWeight: FontWeight.w600,
                        ),
                        side: BorderSide.none,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  festival.description ?? '',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    height: 1.45,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton.tonal(
                    onPressed: onVoir,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Voir'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ImageFestival extends StatelessWidget {
  const _ImageFestival({required this.festival});

  final Festival festival;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final repli = Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            colorScheme.primary,
            colorScheme.secondary,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -20,
            bottom: -20,
            child: Icon(
              Icons.image_outlined,
              size: 120,
              color: colorScheme.onPrimary.withValues(alpha: 0.15),
            ),
          ),
          Center(
            child: Icon(
              Icons.celebration_outlined,
              size: 48,
              color: colorScheme.onPrimary.withValues(alpha: 0.85),
            ),
          ),
        ],
      ),
    );

    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Hero(
        tag: 'festival_image_${festival.id}',
        child: SizedBox.expand(
          child: AffichageImageLocale(
            chemin: festival.image,
            fit: BoxFit.cover,
            repli: repli,
          ),
        ),
      ),
    );
  }
}
