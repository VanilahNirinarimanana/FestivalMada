import 'package:flutter/material.dart';

import 'package:festivalmada/features/accueil/services/donnees_mock.dart';
import 'package:festivalmada/features/accueil/widgets/barre_recherche_festival.dart';
import 'package:festivalmada/features/accueil/widgets/carte_festival.dart';
import 'package:festivalmada/features/accueil/widgets/en_tete_accueil.dart';
import 'package:festivalmada/features/accueil/widgets/liste_categories.dart';

class EcranAccueil extends StatefulWidget {
  const EcranAccueil({super.key});

  @override
  State<EcranAccueil> createState() => _EcranAccueilState();
}

class _EcranAccueilState extends State<EcranAccueil> {
  String _recherche = '';
  String? _categorieSelectionnee;

  List<FestivalMock> get _festivalsFiltres {
    return DonneesMockAccueil.festivals.where((festival) {
      final correspondCategorie = _categorieSelectionnee == null ||
          festival.categorie == _categorieSelectionnee;
      final correspondRecherche = _recherche.isEmpty ||
          festival.nom.toLowerCase().contains(_recherche.toLowerCase()) ||
          festival.region.toLowerCase().contains(_recherche.toLowerCase()) ||
          festival.categorie.toLowerCase().contains(_recherche.toLowerCase());
      return correspondCategorie && correspondRecherche;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final festivals = _festivalsFiltres;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        toolbarHeight: 88,
        title: const EnTeteAccueil(),
        titleSpacing: 16,
      ),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            sliver: SliverToBoxAdapter(
              child: BarreRechercheFestival(
                onChanged: (valeur) {
                  setState(() => _recherche = valeur.trim());
                },
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
            sliver: SliverToBoxAdapter(
              child: Text(
                'Catégories',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            sliver: SliverToBoxAdapter(
              child: ListeCategories(
                categories: DonneesMockAccueil.categories,
                categorieSelectionnee: _categorieSelectionnee,
                onCategorieSelectionnee: (categorie) {
                  setState(() => _categorieSelectionnee = categorie);
                },
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 28, 16, 8),
            sliver: SliverToBoxAdapter(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Festivals',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${festivals.length} résultat${festivals.length > 1 ? 's' : ''}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (festivals.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.search_off_rounded,
                        size: 48,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Aucun festival trouvé',
                        style: theme.textTheme.titleSmall,
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              sliver: SliverList.separated(
                itemCount: festivals.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 16),
                itemBuilder: (context, index) {
                  return CarteFestival(
                    festival: festivals[index],
                    onVoir: () {},
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
