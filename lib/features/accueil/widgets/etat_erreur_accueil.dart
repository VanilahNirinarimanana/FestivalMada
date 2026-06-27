import 'package:flutter/material.dart';

import 'package:festivalmada/shared/widgets/etat_erreur.dart';

class EtatErreurAccueil extends StatelessWidget {
  const EtatErreurAccueil({
    super.key,
    required this.message,
    required this.onReessayer,
  });

  final String message;
  final VoidCallback onReessayer;

  @override
  Widget build(BuildContext context) {
    return EtatErreur(
      message: message,
      onReessayer: onReessayer,
    );
  }
}
