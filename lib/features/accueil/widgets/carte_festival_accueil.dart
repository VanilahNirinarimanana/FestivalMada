import 'package:flutter/material.dart';

import 'package:festivalmada/features/accueil/services/donnees_accueil.dart';
import 'package:festivalmada/features/festivals/widgets/utilitaires_festival.dart';
import 'package:festivalmada/shared/constantes/dimensions_application.dart';
import 'package:festivalmada/shared/widgets/affichage_image_locale.dart';

class CarteFestivalAccueil extends StatelessWidget {
  const CarteFestivalAccueil({
    super.key,
    required this.festivalAccueil,
    required this.onAppuyer,
    this.largeur = DimensionsApplication.largeurCarteAccueil,
    this.afficherFavoris = false,
  });

  final FestivalAccueil festivalAccueil;
  final VoidCallback onAppuyer;
  final double largeur;
  final bool afficherFavoris;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final festival = festivalAccueil.festival;

    return SizedBox(
      width: largeur,
      child: Card(
        margin: EdgeInsets.zero,
        elevation: 2,
        shadowColor: colorScheme.shadow.withValues(alpha: 0.12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onAppuyer,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              AspectRatio(
                aspectRatio: 16 / 10,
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
                              colorScheme.tertiary,
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        child: Center(
                          child: Icon(
                            Icons.celebration_outlined,
                            size: 40,
                            color: colorScheme.onPrimary.withValues(alpha: 0.85),
                          ),
                        ),
                      ),
                    ),
                    if (afficherFavoris && festivalAccueil.nombreFavoris > 0)
                      Positioned(
                        top: 10,
                        right: 10,
                        child: Chip(
                          label: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.favorite_rounded,
                                size: 14,
                                color: colorScheme.error,
                              ),
                              const SizedBox(width: 4),
                              Text('${festivalAccueil.nombreFavoris}'),
                            ],
                          ),
                          visualDensity: VisualDensity.compact,
                          backgroundColor:
                              colorScheme.surface.withValues(alpha: 0.92),
                          side: BorderSide.none,
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      festival.nom,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        letterSpacing: -0.2,
                        height: 1.2,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 14,
                          color: colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            festivalAccueil.nomRegion.isNotEmpty
                                ? festivalAccueil.nomRegion
                                : festival.lieu,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                              height: 1.2,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    if (festivalAccueil.nomOrganisateur.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.person_outline,
                            size: 14,
                            color: colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              festivalAccueil.nomOrganisateur,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                                height: 1.2,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 6),
                    Text(
                      UtilitairesFestival.formaterPeriode(
                        festival.dateDebut,
                        festival.dateFin,
                      ),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w600,
                        height: 1.2,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
