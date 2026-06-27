import 'package:flutter/material.dart';

import 'package:festivalmada/features/profil/services/donnees_profil.dart';
import 'package:festivalmada/features/profil/widgets/photo_profil.dart';
import 'package:festivalmada/features/profil/widgets/utilitaires_profil.dart';

class CarteProfil extends StatelessWidget {
  const CarteProfil({
    super.key,
    required this.donnees,
    this.onModifierPhoto,
  });

  final DonneesProfil donnees;
  final VoidCallback? onModifierPhoto;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final utilisateur = donnees.utilisateur;

    return Card(
      elevation: 2,
      shadowColor: colorScheme.shadow.withValues(alpha: 0.12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            PhotoProfil(
              utilisateur: utilisateur,
              onAppuyer: onModifierPhoto,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${utilisateur.prenom} ${utilisateur.nom}',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    utilisateur.email,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Chip(
                    label: Text(
                      UtilitairesProfil.libelleRole(utilisateur.role),
                    ),
                    backgroundColor: colorScheme.secondaryContainer,
                    side: BorderSide.none,
                    visualDensity: VisualDensity.compact,
                    labelStyle: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSecondaryContainer,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
