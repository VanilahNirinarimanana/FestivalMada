import 'package:flutter/material.dart';

import 'package:festivalmada/shared/models/festival.dart';

class CarteFestival extends StatelessWidget {
  const CarteFestival({
    super.key,
    required this.festival,
    required this.nomRegion,
    required this.nomCategorie,
    this.onVoir,
  });

  final Festival festival;
  final String nomRegion;
  final String nomCategorie;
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
                _InfoLigne(
                  icone: Icons.location_on_outlined,
                  texte: nomRegion.isNotEmpty ? nomRegion : festival.lieu,
                ),
                const SizedBox(height: 6),
                _InfoLigne(
                  icone: Icons.calendar_today_outlined,
                  texte: _formaterPeriode(
                    festival.dateDebut,
                    festival.dateFin,
                  ),
                ),
                const SizedBox(height: 12),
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

  static String _formaterPeriode(DateTime debut, DateTime fin) {
    return '${debut.day.toString().padLeft(2, '0')}/'
        '${debut.month.toString().padLeft(2, '0')}/'
        '${debut.year} – '
        '${fin.day.toString().padLeft(2, '0')}/'
        '${fin.month.toString().padLeft(2, '0')}/'
        '${fin.year}';
  }
}

class _ImageFestival extends StatelessWidget {
  const _ImageFestival({required this.festival});

  final Festival festival;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Hero(
        tag: 'festival_image_${festival.id}',
        child: Container(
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
                  color: Colors.white.withValues(alpha: 0.15),
                ),
              ),
              Center(
                child: Icon(
                  Icons.celebration_outlined,
                  size: 48,
                  color: Colors.white.withValues(alpha: 0.85),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoLigne extends StatelessWidget {
  const _InfoLigne({
    required this.icone,
    required this.texte,
  });

  final IconData icone;
  final String texte;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      children: [
        Icon(
          icone,
          size: 16,
          color: colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            texte,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
          ),
        ),
      ],
    );
  }
}
