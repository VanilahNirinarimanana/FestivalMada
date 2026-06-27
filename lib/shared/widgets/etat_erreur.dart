import 'package:flutter/material.dart';

import 'package:festivalmada/shared/constantes/dimensions_application.dart';

class EtatErreur extends StatelessWidget {
  const EtatErreur({
    super.key,
    required this.message,
    required this.onReessayer,
    this.titre = 'Une erreur est survenue',
  });

  final String message;
  final VoidCallback onReessayer;
  final String titre;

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
                    Icon(
                      Icons.error_outline_rounded,
                      size: DimensionsApplication.iconeXl,
                      color: colorScheme.error,
                    ),
                    const SizedBox(height: DimensionsApplication.espacementL),
                    Text(
                      titre,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: DimensionsApplication.espacementS),
                    Text(
                      _messageAmical(message),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        height: 1.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: DimensionsApplication.espacementXl),
                    FilledButton.icon(
                      onPressed: onReessayer,
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Réessayer'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  static String _messageAmical(String message) {
    final normalise = message.trim();
    if (normalise.isEmpty) {
      return 'Impossible de charger les données. Vérifiez votre connexion puis réessayez.';
    }
    if (normalise.startsWith('Exception:')) {
      return normalise.replaceFirst('Exception:', '').trim();
    }
    if (normalise.startsWith('ArgumentError:')) {
      return normalise.replaceFirst('ArgumentError:', '').trim();
    }
    return normalise;
  }
}
