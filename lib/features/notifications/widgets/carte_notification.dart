import 'package:flutter/material.dart';

import 'package:festivalmada/features/notifications/widgets/utilitaires_notification.dart';
import 'package:festivalmada/shared/models/notification_utilisateur.dart';

class CarteNotification extends StatelessWidget {
  const CarteNotification({
    super.key,
    required this.notification,
    required this.onAppuyer,
    required this.onSupprimer,
  });

  final NotificationUtilisateur notification;
  final VoidCallback onAppuyer;
  final VoidCallback onSupprimer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Dismissible(
      key: ValueKey(notification.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onSupprimer(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: theme.colorScheme.errorContainer,
        child: Icon(
          Icons.delete_outline,
          color: theme.colorScheme.onErrorContainer,
        ),
      ),
      child: Card(
        color: notification.lu
            ? null
            : theme.colorScheme.primaryContainer.withValues(alpha: 0.25),
        child: InkWell(
          onTap: onAppuyer,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  UtilitairesNotification.iconePourType(notification.type),
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        notification.titre,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: notification.lu
                              ? FontWeight.w500
                              : FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        notification.message,
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        UtilitairesNotification.formaterDate(
                          notification.dateCreation,
                        ),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (!notification.lu)
                  Container(
                    width: 10,
                    height: 10,
                    margin: const EdgeInsets.only(top: 4),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
