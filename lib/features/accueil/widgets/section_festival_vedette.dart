import 'package:flutter/material.dart';

import 'package:festivalmada/features/accueil/services/donnees_accueil.dart';
import 'package:festivalmada/features/festivals/widgets/utilitaires_festival.dart';
import 'package:festivalmada/shared/widgets/affichage_image_locale.dart';
import 'package:festivalmada/shared/widgets/ligne_info_compacte.dart';

class SectionFestivalVedette extends StatelessWidget {
  const SectionFestivalVedette({
    super.key,
    required this.festivalAccueil,
    required this.onAppuyer,
  });

  final FestivalAccueil festivalAccueil;
  final VoidCallback onAppuyer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final festival = festivalAccueil.festival;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'À la une',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Card(
          elevation: 3,
          shadowColor: colorScheme.shadow.withValues(alpha: 0.14),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onAppuyer,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      AffichageImageLocale(
                        chemin: festival.image,
                        fit: BoxFit.cover,
                        repli: DecoratedBox(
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
                        ),
                      ),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              colorScheme.scrim.withValues(alpha: 0.55),
                              Colors.transparent,
                            ],
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                          ),
                        ),
                      ),
                      Positioned(
                        right: -24,
                        bottom: -24,
                        child: Icon(
                          Icons.celebration_rounded,
                          size: 140,
                          color: colorScheme.onPrimary.withValues(alpha: 0.12),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Chip(
                              label: const Text('Festival vedette'),
                              backgroundColor:
                                  colorScheme.onPrimary.withValues(alpha: 0.2),
                              labelStyle: theme.textTheme.labelMedium?.copyWith(
                                color: colorScheme.onPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                              side: BorderSide.none,
                            ),
                            const Spacer(),
                            Text(
                              festival.nom,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                color: colorScheme.onPrimary,
                                fontWeight: FontWeight.bold,
                                letterSpacing: -0.4,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LigneInfoCompacte(
                        icone: Icons.location_on_outlined,
                        texte: festivalAccueil.nomRegion.isNotEmpty
                            ? festivalAccueil.nomRegion
                            : festival.lieu,
                        maxLines: 1,
                      ),
                      const SizedBox(height: 6),
                      LigneInfoCompacte(
                        icone: Icons.calendar_today_outlined,
                        texte: UtilitairesFestival.formaterPeriode(
                          festival.dateDebut,
                          festival.dateFin,
                        ),
                        maxLines: 1,
                      ),
                      if (festivalAccueil.nomOrganisateur.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        LigneInfoCompacte(
                          icone: Icons.person_outline,
                          texte:
                              'Organisé par ${festivalAccueil.nomOrganisateur}',
                          maxLines: 1,
                        ),
                      ],
                      const SizedBox(height: 10),
                      Chip(
                        label: Text(festivalAccueil.nomCategorie),
                        visualDensity: VisualDensity.compact,
                        backgroundColor: colorScheme.secondaryContainer,
                        side: BorderSide.none,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
