import 'package:flutter/material.dart';

import 'package:festivalmada/shared/widgets/etat_vide.dart';

class EtatVideFestival extends StatelessWidget {
  const EtatVideFestival({
    super.key,
    this.titre = 'Aucun festival disponible',
    this.message =
        'Les festivals ajoutés par les organisateurs apparaîtront ici.',
    this.icone = Icons.celebration_outlined,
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
    return EtatVide(
      titre: titre,
      message: message,
      icone: icone,
      libelleAction: libelleAction,
      onAction: onAction,
    );
  }
}
