import 'package:flutter/material.dart';

class FestivalMock {
  const FestivalMock({
    required this.nom,
    required this.region,
    required this.periode,
    required this.categorie,
    required this.description,
    required this.couleurDebut,
    required this.couleurFin,
  });

  final String nom;
  final String region;
  final String periode;
  final String categorie;
  final String description;
  final Color couleurDebut;
  final Color couleurFin;
}

class DonneesMockAccueil {
  DonneesMockAccueil._();

  static const List<String> categories = [
    'Musique',
    'Danse',
    'Tradition',
    'Artisanat',
    'Gastronomie',
  ];

  static const List<FestivalMock> festivals = [
    FestivalMock(
      nom: 'Donia',
      region: 'Nosy Be',
      periode: '26 juin – 1 juil. 2026',
      categorie: 'Musique',
      description:
          'Un rendez-vous incontournable mêlant musiques locales et artistes internationaux.',
      couleurDebut: Color(0xFF1B5E20),
      couleurFin: Color(0xFF43A047),
    ),
    FestivalMock(
      nom: 'Madajazzcar',
      region: 'Antananarivo',
      periode: '15 – 24 oct. 2026',
      categorie: 'Musique',
      description:
          'Le plus grand festival de jazz de l\'océan Indien, au cœur de la capitale.',
      couleurDebut: Color(0xFF0D47A1),
      couleurFin: Color(0xFF1976D2),
    ),
    FestivalMock(
      nom: 'Zegny Zo',
      region: 'Mahajanga',
      periode: '10 – 17 mai 2026',
      categorie: 'Danse',
      description:
          'Célébration des danses sakalava et des traditions côtières du grand ouest.',
      couleurDebut: Color(0xFF4A148C),
      couleurFin: Color(0xFF7B1FA2),
    ),
    FestivalMock(
      nom: 'Famadihana',
      region: 'Haute Matsiatra',
      periode: '5 – 12 sept. 2026',
      categorie: 'Tradition',
      description:
          'Retour aux sources autour du culte des ancêtres et des rituels communautaires.',
      couleurDebut: Color(0xFFBF360C),
      couleurFin: Color(0xFFE64A19),
    ),
    FestivalMock(
      nom: 'Rencontre des Artisans',
      region: 'Antsirabe',
      periode: '3 – 10 juil. 2026',
      categorie: 'Artisanat',
      description:
          'Exposition de pièces en raphia, zébu sculpté et broderies des hauts plateaux.',
      couleurDebut: Color(0xFF33691E),
      couleurFin: Color(0xFF689F38),
    ),
    FestivalMock(
      nom: 'Saveurs Malgaches',
      region: 'Toamasina',
      periode: '18 – 25 août 2026',
      categorie: 'Gastronomie',
      description:
          'Dégustations, marchés locaux et rencontres autour de la cuisine malgache.',
      couleurDebut: Color(0xFFE65100),
      couleurFin: Color(0xFFFF9800),
    ),
  ];
}
