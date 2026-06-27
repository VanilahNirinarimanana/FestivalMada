import 'package:flutter/material.dart';

import 'package:festivalmada/features/accueil/views/accueil_view.dart';
import 'package:festivalmada/main.dart';

class EcranAccueil extends StatelessWidget {
  const EcranAccueil({super.key});

  @override
  Widget build(BuildContext context) {
    return AccueilView(
      etatAuthentification: etatAuthentificationApplication,
    );
  }
}
