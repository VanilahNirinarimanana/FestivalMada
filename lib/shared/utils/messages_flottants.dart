import 'package:flutter/material.dart';

import 'package:festivalmada/shared/theme/application_couleurs.dart';

enum TypeMessageFlottant { succes, avertissement, erreur }

class MessagesFlottants {
  MessagesFlottants._();

  static void afficher(
    BuildContext context,
    String message, {
    TypeMessageFlottant type = TypeMessageFlottant.succes,
    Duration duree = const Duration(seconds: 3),
  }) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();

    final (couleurFond, icone) = switch (type) {
      TypeMessageFlottant.succes => (
          ApplicationCouleurs.succes,
          Icons.check_circle_outline_rounded,
        ),
      TypeMessageFlottant.avertissement => (
          ApplicationCouleurs.avertissement,
          Icons.warning_amber_rounded,
        ),
      TypeMessageFlottant.erreur => (
          ApplicationCouleurs.erreur,
          Icons.error_outline_rounded,
        ),
    };

    messenger.showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icone, color: ApplicationCouleurs.surPrimaire, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(color: ApplicationCouleurs.surPrimaire),
              ),
            ),
          ],
        ),
        backgroundColor: couleurFond,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        margin: const EdgeInsets.all(16),
        duration: duree,
      ),
    );
  }

  static void afficherSucces(BuildContext context, String message) {
    afficher(context, message, type: TypeMessageFlottant.succes);
  }

  static void afficherAvertissement(BuildContext context, String message) {
    afficher(context, message, type: TypeMessageFlottant.avertissement);
  }

  static void afficherErreur(BuildContext context, String message) {
    afficher(context, message, type: TypeMessageFlottant.erreur);
  }
}
