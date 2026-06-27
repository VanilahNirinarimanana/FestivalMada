import 'package:flutter/material.dart';

import 'package:festivalmada/features/favoris/views/favoris_view.dart';
import 'package:festivalmada/main.dart';

class EcranFavoris extends StatelessWidget {
  const EcranFavoris({super.key});

  @override
  Widget build(BuildContext context) {
    return FavorisView(
      etatAuthentification: etatAuthentificationApplication,
    );
  }
}
