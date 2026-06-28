import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:festivalmada/shared/config/application_routes.dart';
import 'package:festivalmada/shared/widgets/etat_vide.dart';

class EtatVideFavori extends StatelessWidget {
  const EtatVideFavori({
    super.key,
    this.titre = 'Aucun favori',
    this.message =
        'Ajoutez des festivals à vos favoris depuis leur page de détail.',
    this.icone = Icons.favorite_border_rounded,
  });

  final String titre;
  final String message;
  final IconData icone;

  @override
  Widget build(BuildContext context) {
    return EtatVide(
      centrer: true,
      titre: titre,
      message: message,
      icone: icone,
      libelleAction: 'Explorer les festivals',
      onAction: () => context.go(ApplicationRoutes.festivals),
    );
  }
}
