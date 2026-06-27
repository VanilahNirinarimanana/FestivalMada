import 'package:flutter/material.dart';

import 'package:festivalmada/shared/widgets/etat_vide.dart';

class EtatVideProgramme extends StatelessWidget {
  const EtatVideProgramme({
    super.key,
    this.titre = 'Aucun programme',
    this.message =
        'Les activités planifiées pour ce festival apparaîtront ici.',
    this.icone = Icons.event_note_outlined,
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
