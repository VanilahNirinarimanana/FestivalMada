import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:festivalmada/main.dart';
import 'package:festivalmada/shared/config/application_routes.dart';

class BoutonNotifications extends StatelessWidget {
  const BoutonNotifications({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: etatNotificationsApplication,
      builder: (context, _) {
        final nombreNonLues = etatNotificationsApplication.nombreNonLues;

        return IconButton(
          tooltip: 'Notifications',
          onPressed: () => context.push(ApplicationRoutes.notifications),
          icon: Badge(
            isLabelVisible: nombreNonLues > 0,
            label: Text(
              nombreNonLues > 99 ? '99+' : '$nombreNonLues',
            ),
            child: const Icon(Icons.notifications_outlined),
          ),
        );
      },
    );
  }
}
