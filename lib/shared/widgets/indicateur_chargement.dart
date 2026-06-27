import 'package:flutter/material.dart';

import 'package:festivalmada/shared/constantes/dimensions_application.dart';

class IndicateurChargement extends StatelessWidget {
  const IndicateurChargement({
    super.key,
    this.message,
    this.compact = false,
  });

  const IndicateurChargement.compact({super.key})
      : message = null,
        compact = true;

  final String? message;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final taille = compact ? 22.0 : 36.0;
    final epaisseur = compact ? 2.0 : 3.0;

    final indicateur = SizedBox(
      width: taille,
      height: taille,
      child: CircularProgressIndicator(strokeWidth: epaisseur),
    );

    if (compact) {
      return indicateur;
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(DimensionsApplication.paddingEtat),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            indicateur,
            if (message != null) ...[
              const SizedBox(height: DimensionsApplication.espacementL),
              Text(
                message!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
