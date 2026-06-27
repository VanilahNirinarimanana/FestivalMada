import 'package:flutter/material.dart';

import 'package:festivalmada/features/accueil/services/donnees_accueil.dart';
import 'package:festivalmada/features/accueil/widgets/carte_festival_accueil.dart';

class SectionFestivalsPopulaires extends StatelessWidget {
  const SectionFestivalsPopulaires({
    super.key,
    required this.festivals,
    required this.onFestivalSelectionne,
  });

  final List<FestivalAccueil> festivals;
  final ValueChanged<FestivalAccueil> onFestivalSelectionne;

  @override
  Widget build(BuildContext context) {
    if (festivals.isEmpty) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Festivals populaires',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 248,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: festivals.length,
            separatorBuilder: (context, index) => const SizedBox(width: 14),
            itemBuilder: (context, index) {
              final festivalAccueil = festivals[index];
              return CarteFestivalAccueil(
                festivalAccueil: festivalAccueil,
                largeur: 260,
                afficherFavoris: true,
                onAppuyer: () => onFestivalSelectionne(festivalAccueil),
              );
            },
          ),
        ),
      ],
    );
  }
}
