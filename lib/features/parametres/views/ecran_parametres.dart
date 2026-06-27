import 'package:flutter/material.dart';

import 'package:festivalmada/features/parametres/views/parametres_view.dart';
import 'package:festivalmada/main.dart';

class EcranParametres extends StatelessWidget {
  const EcranParametres({super.key});

  @override
  Widget build(BuildContext context) {
    return ParametresView(
      etatParametres: etatParametresApplication,
    );
  }
}
