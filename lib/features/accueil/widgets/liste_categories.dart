import 'package:flutter/material.dart';

class ListeCategories extends StatelessWidget {
  const ListeCategories({
    super.key,
    required this.categories,
    required this.categorieSelectionnee,
    required this.onCategorieSelectionnee,
  });

  final List<String> categories;
  final String? categorieSelectionnee;
  final ValueChanged<String?> onCategorieSelectionnee;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final categorie = categories[index];
          final estSelectionnee = categorieSelectionnee == categorie;

          return FilterChip(
            label: Text(categorie),
            selected: estSelectionnee,
            showCheckmark: false,
            onSelected: (selectionnee) {
              onCategorieSelectionnee(selectionnee ? categorie : null);
            },
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 4),
          );
        },
      ),
    );
  }
}
