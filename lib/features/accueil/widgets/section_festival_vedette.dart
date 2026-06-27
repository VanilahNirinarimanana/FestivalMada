import 'package:flutter/material.dart';

import 'package:festivalmada/features/accueil/services/donnees_accueil.dart';
import 'package:festivalmada/features/festivals/widgets/utilitaires_festival.dart';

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
                  child: DecoratedBox(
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
                          right: -24,
                          bottom: -24,
                          child: Icon(
                            Icons.celebration_rounded,
                            size: 140,
                            color: Colors.white.withValues(alpha: 0.12),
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
                                    Colors.white.withValues(alpha: 0.2),
                                labelStyle: theme.textTheme.labelMedium
                                    ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                                side: BorderSide.none,
                              ),
                              const Spacer(),
                              Text(
                                festival.nom,
                                style:
                                    theme.textTheme.headlineSmall?.copyWith(
                                  color: Colors.white,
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
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _LigneInfo(
                        icone: Icons.location_on_outlined,
                        texte: festivalAccueil.nomRegion.isNotEmpty
                            ? festivalAccueil.nomRegion
                            : festival.lieu,
                      ),
                      const SizedBox(height: 6),
                      _LigneInfo(
                        icone: Icons.calendar_today_outlined,
                        texte: UtilitairesFestival.formaterPeriode(
                          festival.dateDebut,
                          festival.dateFin,
                        ),
                      ),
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
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            texte,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ),
      ],
    );
  }
}
