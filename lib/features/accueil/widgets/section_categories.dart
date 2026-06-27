import 'package:flutter/material.dart';

import 'package:festivalmada/shared/models/categorie.dart';

class SectionCategories extends StatelessWidget {
  const SectionCategories({
    super.key,
    required this.categories,
    required this.idCategorieSelectionnee,
    required this.onCategorieSelectionnee,
  });

  final List<Categorie> categories;
  final int? idCategorieSelectionnee;
  final ValueChanged<int?> onCategorieSelectionnee;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final categoriesDisponibles =
        categories.where((categorie) => categorie.id != null).toList();

    if (categoriesDisponibles.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Catégories',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 44,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: categoriesDisponibles.length + 1,
            separatorBuilder: (context, index) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              if (index == 0) {
                final toutSelectionne = idCategorieSelectionnee == null;
                return FilterChip(
                  label: const Text('Toutes'),
                  selected: toutSelectionne,
                  showCheckmark: false,
                  onSelected: (_) => onCategorieSelectionnee(null),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                );
              }

              final categorie = categoriesDisponibles[index - 1];
              final estSelectionnee =
                  idCategorieSelectionnee == categorie.id;

              return FilterChip(
                label: Text(categorie.nom),
                selected: estSelectionnee,
                showCheckmark: false,
                onSelected: (selectionnee) {
                  onCategorieSelectionnee(
                    selectionnee ? categorie.id : null,
                  );
                },
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 4),
              );
            },
          ),
        ),
      ],
    );
  }
}
