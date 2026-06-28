import 'package:festivalmada/shared/models/utilisateur.dart';

class StatistiquesProfil {
  const StatistiquesProfil({
    this.nombreFavoris = 0,
    this.nombreFestivals = 0,
    this.nombreFestivalsEnAttente = 0,
    this.nombreFestivalsValides = 0,
    this.nombreUtilisateurs = 0,
    this.nombreFestivalsAValider = 0,
    this.nombreFestivalsTotal = 0,
    this.nombreDemandesOrganisateurEnAttente = 0,
  });

  final int nombreFavoris;
  final int nombreFestivals;
  final int nombreFestivalsEnAttente;
  final int nombreFestivalsValides;
  final int nombreUtilisateurs;
  final int nombreFestivalsAValider;
  final int nombreFestivalsTotal;
  final int nombreDemandesOrganisateurEnAttente;
}

class DonneesProfil {
  const DonneesProfil({
    required this.utilisateur,
    required this.statistiques,
  });

  final Utilisateur utilisateur;
  final StatistiquesProfil statistiques;
}
