import 'dart:io';

import 'package:flutter/material.dart';

class AffichageImageLocale extends StatelessWidget {
  const AffichageImageLocale({
    super.key,
    required this.chemin,
    this.largeur,
    this.hauteur,
    this.fit = BoxFit.cover,
    this.coinsArrondis,
    this.repli,
  });

  final String? chemin;
  final double? largeur;
  final double? hauteur;
  final BoxFit fit;
  final BorderRadius? coinsArrondis;
  final Widget? repli;

  bool get _estCheminAsset =>
      chemin != null && chemin!.startsWith('assets/');

  bool get _fichierExiste {
    if (chemin == null || chemin!.trim().isEmpty || _estCheminAsset) {
      return false;
    }
    return File(chemin!).existsSync();
  }

  @override
  Widget build(BuildContext context) {
    final widgetRepli = repli ?? const SizedBox.shrink();

    if (chemin == null || chemin!.trim().isEmpty) {
      return widgetRepli;
    }

    Widget image;
    if (_estCheminAsset) {
      image = Image.asset(
        chemin!,
        width: largeur,
        height: hauteur,
        fit: fit,
        errorBuilder: (context, error, stackTrace) => widgetRepli,
      );
    } else if (_fichierExiste) {
      image = Image.file(
        File(chemin!),
        width: largeur,
        height: hauteur,
        fit: fit,
        errorBuilder: (context, error, stackTrace) => widgetRepli,
      );
    } else {
      return widgetRepli;
    }

    if (coinsArrondis != null) {
      return ClipRRect(
        borderRadius: coinsArrondis!,
        child: image,
      );
    }

    return image;
  }
}
