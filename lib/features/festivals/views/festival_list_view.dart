import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:festivalmada/shared/widgets/barre_recherche.dart';
import 'package:festivalmada/features/authentification/controllers/controleur_utilisateur.dart';
import 'package:festivalmada/features/authentification/services/etat_authentification.dart';
import 'package:festivalmada/features/festivals/controllers/controleur_categorie.dart';
import 'package:festivalmada/features/festivals/controllers/controleur_festival.dart';
import 'package:festivalmada/features/festivals/controllers/controleur_region.dart';
import 'package:festivalmada/shared/constantes/textes_etats.dart';
import 'package:festivalmada/shared/widgets/etat_erreur.dart';
import 'package:festivalmada/shared/widgets/etat_vide.dart';
import 'package:festivalmada/features/festivals/widgets/filtre_categorie_festival.dart';
import 'package:festivalmada/features/festivals/widgets/filtre_region_festival.dart';
import 'package:festivalmada/features/notifications/widgets/bouton_notifications.dart';
import 'package:festivalmada/shared/config/application_routes.dart';
import 'package:festivalmada/shared/models/categorie.dart';
import 'package:festivalmada/shared/models/festival.dart';
import 'package:festivalmada/shared/models/region.dart';
import 'package:festivalmada/shared/utils/enumerations.dart';
import 'package:festivalmada/shared/utils/filtre_collection.dart';
import 'package:festivalmada/shared/utils/gestion_erreurs.dart';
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
  final ControleurUtilisateur _controleurUtilisateur = ControleurUtilisateur();
  final TextEditingController _controleurRecherche = TextEditingController();

  bool _chargement = true;
  bool _premiereActivation = true;
  String? _messageErreur;
  List<Festival> _festivals = [];
  List<Festival> _festivalsSource = [];
  List<Region> _regions = [];
  List<Categorie> _categories = [];
  Map<int, String> _nomsRegions = {};
  Map<int, String> _nomsCategories = {};
  Map<int, String> _nomsOrganisateurs = {};
  String _termeRecherche = '';
  int? _idRegionSelectionnee;
  int? _idCategorieSelectionnee;

  bool get _estOrganisateur {
    return widget.etatAuthentification.utilisateur?.estOrganisateurEffectif ??
        false;
  }

  bool get _filtresActifs => FiltreCollection.filtresActifs(
        terme: _termeRecherche,
        idRegion: _idRegionSelectionnee,
        idCategorie: _idCategorieSelectionnee,
      );

  @override
  void initState() {
    super.initState();
    _chargerDonnees();
  }

  @override
  void activate() {
    super.activate();
    if (_premiereActivation) {
      _premiereActivation = false;
      return;
    }
    _chargerDonnees();
  }

  @override
  void dispose() {
    _controleurRecherche.dispose();
    super.dispose();
  }

  Future<void> _chargerDonnees() async {
    setState(() {
      _chargement = true;
      _messageErreur = null;
    });

    try {
      final idUtilisateur = widget.etatAuthentification.utilisateur?.id;
      final festivals = await _controleurFestival.obtenirFestivalsCatalogue(
        idUtilisateurCourant: idUtilisateur,
      );
      final categories = await _controleurCategorie.obtenirTous();
      final regions = await _controleurRegion.obtenirTous();
      final idsOrganisateurs =
          festivals.map((festival) => festival.idOrganisateur).toSet();
      final nomsOrganisateurs =
          await _controleurUtilisateur.obtenirNomsParIds(idsOrganisateurs);

      if (!mounted) {
        return;
      }

      setState(() {
        _festivalsSource = festivals;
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
        _nomsOrganisateurs = nomsOrganisateurs;
      });
      _appliquerFiltresLocaux();
    } catch (erreur) {
      if (!mounted) {
        return;
      }
      setState(() {
        _messageErreur = GestionErreurs.messageUtilisateur(erreur);
      });
    } finally {
      if (mounted) {
        setState(() => _chargement = false);
      }
    }
  }

  void _appliquerFiltresLocaux() {
    setState(() {
      _festivals = FiltreCollection.filtrerFestivals(
        source: _festivalsSource,
        terme: _termeRecherche,
        idRegion: _idRegionSelectionnee,
        idCategorie: _idCategorieSelectionnee,
      );
    });
  }

  void _reinitialiserFiltres() {
    _controleurRecherche.clear();
    setState(() {
      _termeRecherche = '';
      _idRegionSelectionnee = null;
      _idCategorieSelectionnee = null;
    });
    _appliquerFiltresLocaux();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Festivals'),
        actions: const [
          BoutonNotifications(),
          SizedBox(width: 8),
        ],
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
                controleur: _controleurRecherche,
                indication: 'Rechercher un festival...',
                onChanged: (valeur) {
                  setState(() => _termeRecherche = valeur.trim());
                  _appliquerFiltresLocaux();
                },
              ),
            ),
          ),
          if (_estOrganisateur &&
              _festivalsSource.any(
                (f) => f.statut == StatutFestival.enAttente,
              ))
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              sliver: SliverToBoxAdapter(
                child: Card(
                  color: theme.colorScheme.tertiaryContainer.withValues(
                    alpha: 0.55,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          color: theme.colorScheme.onTertiaryContainer,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Vos festivals en attente de validation sont visibles ici avec le badge « En attente ».',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onTertiaryContainer,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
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
                  _appliquerFiltresLocaux();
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
                  _appliquerFiltresLocaux();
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
                centrer: true,
                titre: _filtresActifs
                    ? TextesEtats.rechercheVideTitre
                    : _estOrganisateur
                        ? TextesEtats.festivalVideOrganisateurTitre
                        : TextesEtats.festivalVideTitre,
                message: _filtresActifs
                    ? TextesEtats.rechercheVideMessage
                    : _estOrganisateur
                        ? TextesEtats.festivalVideOrganisateurMessage
                        : TextesEtats.festivalVideMessage,
                icone: _filtresActifs
                    ? Icons.search_off_rounded
                    : Icons.celebration_outlined,
                libelleAction:
                    _filtresActifs ? TextesEtats.reinitialiserFiltres : null,
                onAction: _filtresActifs ? _reinitialiserFiltres : null,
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
                    nomOrganisateur:
                        _nomsOrganisateurs[festival.idOrganisateur] ?? '',
                    afficherStatut: festival.statut != StatutFestival.valide,
                    onVoir: () async {
                      await context.push(
                        ApplicationRoutes.detailFestival(festival.id!),
                      );
                      if (mounted) {
                        await _chargerDonnees();
                      }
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
