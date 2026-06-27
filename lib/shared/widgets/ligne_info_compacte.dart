import 'package:flutter/material.dart';

class LigneInfoCompacte extends StatelessWidget {
  const LigneInfoCompacte({
    super.key,
    required this.icone,
    required this.texte,
    this.maxLines = 2,
  });

  final IconData icone;
  final String texte;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      children: [
        Icon(
          icone,
          size: 16,
          color: colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            texte,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
            maxLines: maxLines,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
