import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:festivalmada/shared/utils/navigation_retour.dart';

/// Intercepte le bouton retour système pour revenir à l'écran précédent.
class EcranAvecRetour extends StatelessWidget {
  const EcranAvecRetour({
    super.key,
    required this.child,
    this.routeSecours,
  });

  final Widget child;
  final String? routeSecours;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: context.canPop(),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          NavigationRetour.retour(context, routeSecours: routeSecours);
        }
      },
      child: child,
    );
  }
}
