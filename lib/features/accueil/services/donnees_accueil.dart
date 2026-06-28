import 'package:festivalmada/shared/models/categorie.dart';
import 'package:festivalmada/shared/models/festival.dart';

class FestivalAccueil {
  const FestivalAccueil({
    required this.festival,
    required this.nomRegion,
    required this.nomCategorie,
    this.nomOrganisateur = '',
    this.nombreFavoris = 0,
  });

  final Festival festival;
  final String nomRegion;
  final String nomCategorie;
  final String nomOrganisateur;
  final int nombreFavoris;
}

class DonneesAccueil {
  const DonneesAccueil({
    required this.categories,
    required this.festivalsAVenir,
    required this.festivalsPopulaires,
    required this.resultatsRecherche,
    required this.aucunFestival,
    this.festivalVedette,
  });

  final List<Categorie> categories;
  final FestivalAccueil? festivalVedette;
  final List<FestivalAccueil> festivalsAVenir;
  final List<FestivalAccueil> festivalsPopulaires;
  final List<FestivalAccueil> resultatsRecherche;
  final bool aucunFestival;
}
