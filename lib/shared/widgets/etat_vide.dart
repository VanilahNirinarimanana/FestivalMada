import 'package:flutter/material.dart';

import 'package:festivalmada/shared/constantes/dimensions_application.dart';

class EtatVide extends StatelessWidget {
  const EtatVide({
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
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return LayoutBuilder(
      builder: (context, contraintes) {
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: contraintes.maxHeight),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(
                  DimensionsApplication.paddingEtat,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(
                        DimensionsApplication.espacementXl,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.primaryContainer.withValues(
                          alpha: 0.45,
                        ),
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
                      const SizedBox(
                        height: DimensionsApplication.espacementXl,
                      ),
                      FilledButton.icon(
                        onPressed: onAction,
                        icon: const Icon(Icons.explore_outlined),
                        label: Text(libelleAction!),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
