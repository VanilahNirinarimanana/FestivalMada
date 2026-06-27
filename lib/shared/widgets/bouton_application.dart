import 'package:flutter/material.dart';

import 'package:festivalmada/shared/constantes/dimensions_application.dart';
import 'package:festivalmada/shared/widgets/indicateur_chargement.dart';

class BoutonApplication extends StatelessWidget {
  const BoutonApplication({
    super.key,
    required this.libelle,
    required this.onPressed,
    this.chargement = false,
    this.icone,
    this.etendu = true,
  });

  final String libelle;
  final VoidCallback? onPressed;
  final bool chargement;
  final IconData? icone;
  final bool etendu;

  @override
  Widget build(BuildContext context) {
    final bouton = FilledButton(
      onPressed: chargement ? null : onPressed,
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, DimensionsApplication.hauteurBouton),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DimensionsApplication.rayonS),
        ),
      ),
      child: chargement
          ? const IndicateurChargement.compact()
          : icone != null
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icone, size: 20),
                    const SizedBox(width: 8),
                    Text(libelle),
                  ],
                )
              : Text(libelle),
    );

    if (etendu) {
      return SizedBox(width: double.infinity, child: bouton);
    }

    return bouton;
  }
}
