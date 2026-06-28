import 'package:flutter/material.dart';

import 'package:festivalmada/shared/widgets/etat_vide.dart';

class EtatReferenceManquante extends StatelessWidget {
  const EtatReferenceManquante({
    super.key,
    required this.regionsVides,
    required this.categoriesVides,
  });

  final bool regionsVides;
  final bool categoriesVides;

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
      message: messages.join('\n'),
      icone: Icons.info_outline_rounded,
    );
  }
}
