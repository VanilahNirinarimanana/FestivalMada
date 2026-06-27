import 'package:flutter/material.dart';

import 'package:festivalmada/shared/models/categorie.dart';

class FiltreCategorieFestival extends StatelessWidget {
  const FiltreCategorieFestival({
    super.key,
    required this.categories,
    required this.idCategorieSelectionnee,
    required this.onSelectionChanged,
  });

  final List<Categorie> categories;
  final int? idCategorieSelectionnee;
  final ValueChanged<int?> onSelectionChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Catégorie',
          style: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<int?>(
          key: ValueKey(idCategorieSelectionnee),
          initialValue: idCategorieSelectionnee,
          isExpanded: true,
          decoration: const InputDecoration(
            labelText: 'Filtrer par catégorie',
            prefixIcon: Icon(Icons.category_outlined),
          ),
          items: [
            const DropdownMenuItem<int?>(
              value: null,
              child: Text('Toutes les catégories'),
            ),
            ...categories.where((categorie) => categorie.id != null).map(
                  (categorie) => DropdownMenuItem<int?>(
                    value: categorie.id,
                    child: Text(categorie.nom),
                  ),
                ),
          ],
          onChanged: onSelectionChanged,
        ),
      ],
    );
  }
}
