import 'package:flutter/material.dart';

import 'package:festivalmada/features/festivals/controllers/controleur_categorie.dart';
import 'package:festivalmada/features/festivals/controllers/controleur_festival.dart';
import 'package:festivalmada/features/festivals/controllers/controleur_region.dart';
import 'package:festivalmada/features/accueil/widgets/barre_recherche_festival.dart';
import 'package:festivalmada/features/accueil/widgets/en_tete_accueil.dart';
import 'package:festivalmada/features/accueil/widgets/liste_categories.dart';
import 'package:festivalmada/shared/models/categorie.dart';
import 'package:festivalmada/shared/models/festival.dart';
import 'package:festivalmada/shared/widgets/carte_festival.dart';

class EcranAccueil extends StatefulWidget {
  const EcranAccueil({super.key});

  @override
  State<EcranAccueil> createState() => _EcranAccueilState();
}

class _EcranAccueilState extends State<EcranAccueil> {
  final ControleurFestival _controleurFestival = ControleurFestival();
  final ControleurCategorie _controleurCategorie = ControleurCategorie();
  final ControleurRegion _controleurRegion = ControleurRegion();

  bool _chargement = true;
  List<Festival> _festivals = [];
  List<Categorie> _categories = [];
  Map<int, String> _nomsRegions = {};
  Map<int, String> _nomsCategories = {};
  String _recherche = '';
  String? _categorieSelectionnee;

  @override
  void initState() {
    super.initState();
    _chargerDonnees();
  }

  Future<void> _chargerDonnees() async {
    try {
      final festivals = await _controleurFestival.obtenirTous();
      final categories = await _controleurCategorie.obtenirTous();
      final regions = await _controleurRegion.obtenirTous();

      if (!mounted) {
        return;
      }

      setState(() {
        _festivals = festivals;
        _categories = categories;
        _nomsRegions = {
          for (final region in regions)
            if (region.id != null) region.id!: region.nom,
        };
        _nomsCategories = {
          for (final categorie in categories)
            if (categorie.id != null) categorie.id!: categorie.nom,
        };
      });
    } finally {
      if (mounted) {
        setState(() => _chargement = false);
      }
    }
  }

  List<Festival> get _festivalsFiltres {
    return _festivals.where((festival) {
      final nomRegion = _nomsRegions[festival.idRegion] ?? '';
      final nomCategorie = _nomsCategories[festival.idCategorie] ?? '';
      final correspondCategorie = _categorieSelectionnee == null ||
          nomCategorie == _categorieSelectionnee;
      final correspondRecherche = _recherche.isEmpty ||
          festival.nom.toLowerCase().contains(_recherche.toLowerCase()) ||
          nomRegion.toLowerCase().contains(_recherche.toLowerCase()) ||
          nomCategorie.toLowerCase().contains(_recherche.toLowerCase()) ||
          festival.lieu.toLowerCase().contains(_recherche.toLowerCase());
      return correspondCategorie && correspondRecherche;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_chargement) {
      return Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          toolbarHeight: 88,
          title: const EnTeteAccueil(),
          titleSpacing: 16,
        ),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    final festivals = _festivalsFiltres;
    final nomsCategories = _categories.map((categorie) => categorie.nom).toList();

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
          if (nomsCategories.isNotEmpty) ...[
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
                  categories: nomsCategories,
                  categorieSelectionnee: _categorieSelectionnee,
                  onCategorieSelectionnee: (categorie) {
                    setState(() => _categorieSelectionnee = categorie);
                  },
                ),
              ),
            ),
          ],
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
                  final festival = festivals[index];
                  return CarteFestival(
                    festival: festival,
                    nomRegion: _nomsRegions[festival.idRegion] ?? '',
                    nomCategorie: _nomsCategories[festival.idCategorie] ?? '',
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
