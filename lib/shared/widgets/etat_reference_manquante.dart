import 'package:flutter/material.dart';

import 'package:festivalmada/shared/widgets/etat_vide.dart';

class EtatReferenceManquante extends StatelessWidget {
  const EtatReferenceManquante({
    super.key,
    required this.regionsVides,
    required this.categoriesVides,
    this.onReessayer,
  });

  final bool regionsVides;
  final bool categoriesVides;
  final Future<void> Function()? onReessayer;

  @override
  Widget build(BuildContext context) {
    final messages = <String>[];
    if (regionsVides) {
      messages.add('Aucune région enregistrée.');
    }
    if (categoriesVides) {
      messages.add('Aucune catégorie enregistrée.');
    }

    return EtatVide(
      centrer: true,
      titre: 'Données de référence manquantes',
      message:
          '${messages.join('\n')}\n\nLes données seront recréées automatiquement.',
      icone: Icons.info_outline_rounded,
      libelleAction: onReessayer != null ? 'Recharger' : null,
      onAction: onReessayer != null ? () => onReessayer!() : null,
    );
  }
}
