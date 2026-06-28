import 'package:flutter/material.dart';

import 'package:festivalmada/shared/constantes/dimensions_application.dart';
import 'package:festivalmada/shared/constantes/textes_etats.dart';

class EtatVide extends StatelessWidget {
  const EtatVide({
    super.key,
    required this.titre,
    required this.message,
    this.icone = Icons.inbox_outlined,
    this.libelleAction,
    this.onAction,
    this.centrer = false,
  });

  final String titre;
  final String message;
  final IconData icone;
  final String? libelleAction;
  final VoidCallback? onAction;
  final bool centrer;

  @override
  Widget build(BuildContext context) {
    final contenu = Padding(
      padding: const EdgeInsets.all(DimensionsApplication.paddingEtat),
      child: _ContenuEtatVide(
        titre: titre,
        message: message,
        icone: icone,
        libelleAction: libelleAction,
        onAction: onAction,
      ),
    );

    if (centrer) {
      return Center(child: contenu);
    }

    return contenu;
  }
}

class _ContenuEtatVide extends StatelessWidget {
  const _ContenuEtatVide({
    required this.titre,
    required this.message,
    required this.icone,
    this.libelleAction,
    this.onAction,
  });

  final String titre;
  final String message;
  final IconData icone;
  final String? libelleAction;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(DimensionsApplication.espacementXl),
          decoration: BoxDecoration(
            color: colorScheme.primaryContainer.withValues(alpha: 0.45),
            shape: BoxShape.circle,
          ),
          child: Icon(
            icone,
            size: DimensionsApplication.iconeL,
            color: colorScheme.primary,
          ),
        ),
        const SizedBox(height: DimensionsApplication.espacementXl),
        Text(
          titre,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: DimensionsApplication.espacementS),
        Text(
          message,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
            height: 1.5,
          ),
          textAlign: TextAlign.center,
        ),
        if (libelleAction != null && onAction != null) ...[
          const SizedBox(height: DimensionsApplication.espacementXl),
          FilledButton.icon(
            onPressed: onAction,
            icon: Icon(
              libelleAction == TextesEtats.reinitialiserFiltres
                  ? Icons.filter_alt_off_rounded
                  : Icons.explore_outlined,
            ),
            label: Text(libelleAction!),
          ),
        ],
      ],
    );
  }
}

/// État vide centré dans une liste défilable (RefreshIndicator, ListView).
class EtatVideListe extends StatelessWidget {
  const EtatVideListe({
    super.key,
    required this.titre,
    required this.message,
    this.icone = Icons.inbox_outlined,
    this.libelleAction,
    this.onAction,
  });

  final String titre;
  final String message;
  final IconData icone;
  final String? libelleAction;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final hauteurViewport = MediaQuery.sizeOf(context).height;
    final hauteurMin = (hauteurViewport * 0.45).clamp(240.0, 420.0);

    return SizedBox(
      height: hauteurMin,
      child: EtatVide(
        titre: titre,
        message: message,
        icone: icone,
        libelleAction: libelleAction,
        onAction: onAction,
        centrer: true,
      ),
    );
  }
}
