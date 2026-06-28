import 'package:flutter/material.dart';

import 'package:festivalmada/shared/constantes/chemins_assets.dart';

class LogoApplication extends StatelessWidget {
  const LogoApplication({
    super.key,
    this.taille = 96,
    this.afficherOmbre = true,
    this.coinsArrondis = 20,
  });

  final double taille;
  final bool afficherOmbre;
  final double coinsArrondis;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: taille,
      height: taille,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(coinsArrondis),
        boxShadow: afficherOmbre
            ? [
                BoxShadow(
                  color: colorScheme.primary.withValues(alpha: 0.22),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(coinsArrondis),
        child: Image.asset(
          CheminsAssets.logoFestivalMada,
          width: taille,
          height: taille,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: colorScheme.primaryContainer,
              child: Icon(
                Icons.celebration_rounded,
                size: taille * 0.5,
                color: colorScheme.onPrimaryContainer,
              ),
            );
          },
        ),
      ),
    );
  }
}
