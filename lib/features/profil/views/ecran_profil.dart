import 'package:flutter/material.dart';

import 'package:festivalmada/features/profil/views/profil_view.dart';
import 'package:festivalmada/main.dart';

class EcranProfil extends StatelessWidget {
  const EcranProfil({super.key});

  @override
  Widget build(BuildContext context) {
    return ProfilView(
      etatAuthentification: etatAuthentificationApplication,
    );
  }
}
