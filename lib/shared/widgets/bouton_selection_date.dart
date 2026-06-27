import 'package:flutter/material.dart';

class BoutonSelectionDate extends StatelessWidget {
  const BoutonSelectionDate({
    super.key,
    required this.etiquette,
    required this.valeurPrincipale,
    this.valeurSecondaire,
    required this.onPressed,
  });

  final String etiquette;
  final String valeurPrincipale;
  final String? valeurSecondaire;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        alignment: Alignment.centerLeft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            etiquette,
            style: theme.textTheme.labelSmall,
          ),
          if (valeurSecondaire != null) ...[
            const SizedBox(height: 4),
            Text(
              valeurSecondaire!,
              style: theme.textTheme.bodySmall,
            ),
          ],
          SizedBox(height: valeurSecondaire != null ? 2 : 4),
          Text(
            valeurPrincipale,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
