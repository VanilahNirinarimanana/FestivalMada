import 'package:festivalmada/features/accueil/repositories/depot_accueil.dart';
import 'package:festivalmada/features/accueil/services/donnees_accueil.dart';
import 'package:festivalmada/features/festivals/repositories/depot_categorie.dart';
import 'package:festivalmada/features/festivals/repositories/depot_region.dart';
import 'package:festivalmada/shared/models/festival.dart';
import 'package:festivalmada/shared/utils/gestion_erreurs.dart';

class ServiceAccueil {
  ServiceAccueil({
    DepotAccueil? depotAccueil,
    DepotCategorie? depotCategorie,
    DepotRegion? depotRegion,
  })  : _depotAccueil = depotAccueil ?? DepotAccueil(),
        _depotCategorie = depotCategorie ?? DepotCategorie(),
        _depotRegion = depotRegion ?? DepotRegion();

  static const int _limiteAVenir = 10;
  static const int _limitePopulaires = 10;

  final DepotAccueil _depotAccueil;
  final DepotCategorie _depotCategorie;
  final DepotRegion _depotRegion;

  Future<DonneesAccueil> chargerAccueil({
    String? terme,
    int? idCategorie,
  }) {
    return GestionErreurs.executer(() async {
    final categories = await _depotCategorie.obtenirTous();
    final regions = await _depotRegion.obtenirTous();
    final nomsRegions = {
      for (final region in regions)
        if (region.id != null) region.id!: region.nom,
    };
    final nomsCategories = {
      for (final categorie in categories)
        if (categorie.id != null) categorie.id!: categorie.nom,
    };

    final aucunFestival = !await _depotAccueil.existeFestivalValide();
    final termeRecherche = terme?.trim() ?? '';

    if (termeRecherche.isNotEmpty) {
      final festivals = await _depotAccueil.rechercher(
        terme: termeRecherche,
        idCategorie: idCategorie,
      );

      return DonneesAccueil(
        categories: categories,
        festivalsAVenir: const [],
        festivalsPopulaires: const [],
        resultatsRecherche: _enrichirFestivals(
          festivals,
          nomsRegions,
          nomsCategories,
        ),
        aucunFestival: aucunFestival,
      );
    }

    final festivalVedette = await _depotAccueil.obtenirFestivalVedette(
      idCategorie: idCategorie,
    );
    final festivalsAVenir = await _depotAccueil.listerFestivalsAVenir(
      limite: _limiteAVenir,
      idCategorie: idCategorie,
    );
    final festivalsPopulaires =
        await _depotAccueil.listerFestivalsPopulaires(
      limite: _limitePopulaires,
      idCategorie: idCategorie,
    );

    FestivalAccueil? vedetteEnrichie;
    if (festivalVedette != null) {
      vedetteEnrichie = _enrichirFestival(
        festivalVedette,
        nomsRegions,
        nomsCategories,
      );
    }

    return DonneesAccueil(
      categories: categories,
      festivalVedette: vedetteEnrichie,
      festivalsAVenir: _enrichirFestivals(
        festivalsAVenir,
        nomsRegions,
        nomsCategories,
      ),
      festivalsPopulaires: festivalsPopulaires
          .map(
            (resultat) => _enrichirFestival(
              resultat.festival,
              nomsRegions,
              nomsCategories,
              nombreFavoris: resultat.nombreFavoris,
            ),
          )
          .toList(),
      resultatsRecherche: const [],
      aucunFestival: aucunFestival,
    );
    });
  }

  List<FestivalAccueil> _enrichirFestivals(
    List<Festival> festivals,
    Map<int, String> nomsRegions,
    Map<int, String> nomsCategories,
  ) {
    return festivals
        .map(
          (festival) => _enrichirFestival(
            festival,
            nomsRegions,
            nomsCategories,
          ),
        )
        .toList();
  }

  FestivalAccueil _enrichirFestival(
    Festival festival,
    Map<int, String> nomsRegions,
    Map<int, String> nomsCategories, {
    int nombreFavoris = 0,
  }) {
    return FestivalAccueil(
      festival: festival,
      nomRegion: nomsRegions[festival.idRegion] ?? '',
      nomCategorie: nomsCategories[festival.idCategorie] ?? '',
      nombreFavoris: nombreFavoris,
    );
  }
}
