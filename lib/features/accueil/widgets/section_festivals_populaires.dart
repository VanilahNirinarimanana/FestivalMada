import 'package:flutter/material.dart';

import 'package:festivalmada/features/accueil/services/donnees_accueil.dart';
import 'package:festivalmada/features/accueil/widgets/carte_festival_accueil.dart';
import 'package:festivalmada/shared/constantes/dimensions_application.dart';

class SectionFestivalsPopulaires extends StatelessWidget {
  const SectionFestivalsPopulaires({
    super.key,
    required this.festivals,
    required this.onFestivalSelectionne,
  });

  final List<FestivalAccueil> festivals;
  final ValueChanged<FestivalAccueil> onFestivalSelectionne;

  double _hauteurListe(BuildContext context) {
    final echelle = MediaQuery.textScalerOf(context).scale(1);
    return DimensionsApplication.hauteurCarteAccueil * echelle.clamp(1.0, 1.35);
  }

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
        const SizedBox(height: DimensionsApplication.espacementM),
        SizedBox(
          height: _hauteurListe(context),
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: festivals.length,
            separatorBuilder: (context, index) =>
                const SizedBox(width: DimensionsApplication.espacementM),
            itemBuilder: (context, index) {
              final festivalAccueil = festivals[index];
              return CarteFestivalAccueil(
                festivalAccueil: festivalAccueil,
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
