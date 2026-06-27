import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:festivalmada/shared/widgets/barre_recherche.dart';
import 'package:festivalmada/features/authentification/services/etat_authentification.dart';
import 'package:festivalmada/features/festivals/controllers/controleur_categorie.dart';
import 'package:festivalmada/features/festivals/controllers/controleur_festival.dart';
import 'package:festivalmada/features/festivals/controllers/controleur_region.dart';
import 'package:festivalmada/shared/constantes/textes_etats.dart';
import 'package:festivalmada/shared/widgets/etat_erreur.dart';
import 'package:festivalmada/shared/widgets/etat_vide.dart';
import 'package:festivalmada/features/festivals/widgets/filtre_categorie_festival.dart';
import 'package:festivalmada/features/festivals/widgets/filtre_region_festival.dart';
import 'package:festivalmada/shared/config/application_routes.dart';
import 'package:festivalmada/shared/models/categorie.dart';
import 'package:festivalmada/shared/models/festival.dart';
import 'package:festivalmada/shared/models/region.dart';
import 'package:festivalmada/shared/utils/enumerations.dart';
import 'package:festivalmada/shared/widgets/indicateur_chargement.dart';
import 'package:festivalmada/shared/widgets/carte_festival.dart';

class FestivalListView extends StatefulWidget {
  const FestivalListView({
    super.key,
    required this.etatAuthentification,
  });

  final EtatAuthentification etatAuthentification;

  @override
  State<FestivalListView> createState() => _FestivalListViewState();
}

class _FestivalListViewState extends State<FestivalListView> {
  final ControleurFestival _controleurFestival = ControleurFestival();
  final ControleurCategorie _controleurCategorie = ControleurCategorie();
  final ControleurRegion _controleurRegion = ControleurRegion();

  bool _chargement = true;
  String? _messageErreur;
  List<Festival> _festivals = [];
  List<Region> _regions = [];
  List<Categorie> _categories = [];
  Map<int, String> _nomsRegions = {};
  Map<int, String> _nomsCategories = {};
  String _termeRecherche = '';
  int? _idRegionSelectionnee;
  int? _idCategorieSelectionnee;

  bool get _estOrganisateur {
    final role = widget.etatAuthentification.utilisateur?.role;
    return role == RoleUtilisateur.organisateur ||
        role == RoleUtilisateur.administrateur;
  }

  @override
  void initState() {
    super.initState();
    _chargerDonnees();
  }

  Future<void> _chargerDonnees() async {
    setState(() {
      _chargement = true;
      _messageErreur = null;
    });

    try {
      final festivals = await _controleurFestival.rechercher(
        terme: _termeRecherche.isEmpty ? null : _termeRecherche,
        idRegion: _idRegionSelectionnee,
        idCategorie: _idCategorieSelectionnee,
      );
      final categories = await _controleurCategorie.obtenirTous();
      final regions = await _controleurRegion.obtenirTous();

      if (!mounted) {
        return;
      }

      setState(() {
        _festivals = festivals;
        _regions = regions;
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
    } catch (erreur) {
      if (!mounted) {
        return;
      }
      setState(() {
        _messageErreur = erreur.toString();
      });
    } finally {
      if (mounted) {
        setState(() => _chargement = false);
      }
    }
  }

  void _appliquerFiltres() {
    _chargerDonnees();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Festivals'),
      ),
      floatingActionButton: _estOrganisateur
          ? FloatingActionButton.extended(
              onPressed: () async {
                await context.push(ApplicationRoutes.ajouterFestival);
                if (mounted) {
                  await _chargerDonnees();
                }
              },
              icon: const Icon(Icons.add_rounded),
              label: const Text('Ajouter'),
            )
          : null,
      body: _construireCorps(theme),
    );
  }

  Widget _construireCorps(ThemeData theme) {
    if (_chargement) {
      return const IndicateurChargement();
    }

    if (_messageErreur != null) {
      return EtatErreur(
        message: _messageErreur!,
        onReessayer: _chargerDonnees,
      );
    }

    return RefreshIndicator(
      onRefresh: _chargerDonnees,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            sliver: SliverToBoxAdapter(
              child: BarreRecherche(
                indication: 'Rechercher un festival...',
                onChanged: (valeur) {
                  setState(() => _termeRecherche = valeur.trim());
                  _appliquerFiltres();
                },
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
            sliver: SliverToBoxAdapter(
              child: FiltreRegionFestival(
                regions: _regions,
                idRegionSelectionnee: _idRegionSelectionnee,
                onSelectionChanged: (valeur) {
                  setState(() => _idRegionSelectionnee = valeur);
                  _appliquerFiltres();
                },
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            sliver: SliverToBoxAdapter(
              child: FiltreCategorieFestival(
                categories: _categories,
                idCategorieSelectionnee: _idCategorieSelectionnee,
                onSelectionChanged: (valeur) {
                  setState(() => _idCategorieSelectionnee = valeur);
                  _appliquerFiltres();
                },
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
            sliver: SliverToBoxAdapter(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Résultats',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${_festivals.length} festival${_festivals.length > 1 ? 's' : ''}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_festivals.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EtatVide(
                titre: _termeRecherche.isNotEmpty ||
                        _idRegionSelectionnee != null ||
                        _idCategorieSelectionnee != null
                    ? 'Aucun festival trouvé'
                    : TextesEtats.festivalVideTitre,
                message: _termeRecherche.isNotEmpty ||
                        _idRegionSelectionnee != null ||
                        _idCategorieSelectionnee != null
                    ? 'Modifiez vos critères de recherche ou de filtre.'
                    : TextesEtats.festivalVideMessage,
                icone: _termeRecherche.isNotEmpty ||
                        _idRegionSelectionnee != null ||
                        _idCategorieSelectionnee != null
                    ? Icons.search_off_rounded
                    : Icons.celebration_outlined,
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
              sliver: SliverList.separated(
                itemCount: _festivals.length,
                separatorBuilder: (context, index) => const SizedBox(height: 16),
                itemBuilder: (context, index) {
                  final festival = _festivals[index];
                  return CarteFestival(
                    festival: festival,
                    nomRegion: _nomsRegions[festival.idRegion] ?? '',
                    nomCategorie: _nomsCategories[festival.idCategorie] ?? '',
                    onVoir: () {
                      context.push(
                        ApplicationRoutes.detailFestival(festival.id!),
                      );
                    },
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
