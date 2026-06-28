import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:festivalmada/shared/config/application_routes.dart';

class NavigationRetour {
  NavigationRetour._();

  /// Revient à l'écran précédent dans la pile de navigation.
  static void retour(BuildContext context, {String? routeSecours}) {
    if (context.canPop()) {
      context.pop();
      return;
    }
    context.go(routeSecours ?? ApplicationRoutes.accueil);
  }

  static AppBar appBar({
    required BuildContext context,
    required String titre,
    List<Widget>? actions,
  }) {
    return AppBar(
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_rounded),
        tooltip: 'Retour',
        onPressed: () => retour(context),
      ),
      automaticallyImplyLeading: false,
      title: Text(titre),
      actions: actions,
    );
  }
}
