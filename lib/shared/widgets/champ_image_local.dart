import 'package:flutter/material.dart';

import 'package:festivalmada/shared/utils/gestion_erreurs.dart';
import 'package:festivalmada/shared/utils/messages_flottants.dart';
import 'package:festivalmada/shared/utils/selecteur_image.dart';
import 'package:festivalmada/shared/widgets/affichage_image_locale.dart';

class ChampImageLocal extends StatelessWidget {
  const ChampImageLocal({
    super.key,
    required this.cheminActuel,
    required this.onCheminModifie,
    this.etiquette = 'Image',
    this.hauteurApercu = 180,
    this.desactive = false,
  });

  final String? cheminActuel;
  final ValueChanged<String?> onCheminModifie;
  final String etiquette;
  final double hauteurApercu;
  final bool desactive;

  Future<void> _selectionnerImage(BuildContext context) async {
    if (desactive) {
      return;
    }

    try {
      final chemin = await SelecteurImage.selectionnerDepuisGalerie(context);
      if (chemin != null) {
        onCheminModifie(chemin);
      }
    } on Object catch (erreur) {
      if (context.mounted) {
        MessagesFlottants.afficherErreur(
          context,
          GestionErreurs.messageUtilisateur(erreur),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final possedeImage =
        cheminActuel != null && cheminActuel!.trim().isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          etiquette,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        GestureDetector(
          onTap: desactive ? null : () => _selectionnerImage(context),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: hauteurApercu,
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: colorScheme.outlineVariant,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: possedeImage
                ? Stack(
                    fit: StackFit.expand,
                    children: [
                      AffichageImageLocale(
                        chemin: cheminActuel,
                        fit: BoxFit.cover,
                        repli: _ApercuVide(colorScheme: colorScheme),
                      ),
                      if (!desactive)
                        Positioned(
                          right: 8,
                          top: 8,
                          child: Material(
                            color: colorScheme.surface.withValues(alpha: 0.92),
                            shape: const CircleBorder(),
                            child: IconButton(
                              tooltip: 'Supprimer l\'image',
                              icon: Icon(
                                Icons.close_rounded,
                                color: colorScheme.error,
                              ),
                              onPressed: () => onCheminModifie(null),
                            ),
                          ),
                        ),
                    ],
                  )
                : _ApercuVide(colorScheme: colorScheme),
          ),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: desactive ? null : () => _selectionnerImage(context),
          icon: const Icon(Icons.photo_library_outlined),
          label: Text(
            possedeImage ? 'Changer l\'image' : 'Choisir depuis la galerie',
          ),
        ),
      ],
    );
  }
}

class _ApercuVide extends StatelessWidget {
  const _ApercuVide({required this.colorScheme});

  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.add_photo_alternate_outlined,
            size: 40,
            color: colorScheme.primary.withValues(alpha: 0.7),
          ),
          const SizedBox(height: 8),
          Text(
            'Appuyez pour sélectionner une image',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
