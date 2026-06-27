import 'package:flutter/material.dart';

import 'package:festivalmada/shared/constantes/dimensions_application.dart';

class BarreRecherche extends StatelessWidget {
  const BarreRecherche({
    super.key,
    this.controleur,
    this.indication = 'Rechercher...',
    this.onChanged,
    this.onSubmitted,
  });

  final TextEditingController? controleur;
  final String indication;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final controleurLocal = controleur;

    final decoration = InputDecoration(
      hintText: indication,
      prefixIcon: Icon(
        Icons.search_rounded,
        color: colorScheme.onSurfaceVariant,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(DimensionsApplication.rayonM),
        borderSide: BorderSide.none,
      ),
      filled: true,
      fillColor: colorScheme.surface,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: DimensionsApplication.paddingEcran,
        vertical: 14,
      ),
    );

    final champ = controleurLocal == null
        ? TextField(
            onChanged: onChanged,
            onSubmitted: onSubmitted,
            textInputAction: TextInputAction.search,
            decoration: decoration,
          )
        : ValueListenableBuilder<TextEditingValue>(
            valueListenable: controleurLocal,
            builder: (context, valeur, _) {
              return TextField(
                controller: controleurLocal,
                onChanged: onChanged,
                onSubmitted: onSubmitted,
                textInputAction: TextInputAction.search,
                decoration: decoration.copyWith(
                  suffixIcon: valeur.text.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            controleurLocal.clear();
                            onChanged?.call('');
                          },
                          icon: Icon(
                            Icons.close_rounded,
                            color: colorScheme.onSurfaceVariant,
                          ),
                          tooltip: 'Effacer',
                        )
                      : null,
                ),
              );
            },
          );

    return Material(
      elevation: 1,
      shadowColor: colorScheme.shadow.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(DimensionsApplication.rayonM),
      color: colorScheme.surface,
      child: champ,
    );
  }
}
