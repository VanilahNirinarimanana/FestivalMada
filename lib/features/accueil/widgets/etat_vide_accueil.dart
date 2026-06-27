import 'package:flutter/material.dart';

import 'package:festivalmada/shared/widgets/etat_vide.dart';

class EtatVideAccueil extends StatelessWidget {
  const EtatVideAccueil({
    super.key,
    this.titre = 'Aucun festival pour le moment',
    this.message =
        'Les festivals validés par les organisateurs apparaîtront ici dès leur publication.',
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
