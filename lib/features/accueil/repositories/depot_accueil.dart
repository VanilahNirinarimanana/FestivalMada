import 'package:sqflite/sqflite.dart';

import 'package:festivalmada/shared/database/service_base_donnees.dart';
import 'package:festivalmada/shared/models/festival.dart';
import 'package:festivalmada/shared/utils/enumerations.dart';

class ResultatFestivalPopulaire {
  const ResultatFestivalPopulaire({
    required this.festival,
    required this.nombreFavoris,
  });

  final Festival festival;
  final int nombreFavoris;
}

class DepotAccueil {
  DepotAccueil({ServiceBaseDonnees? serviceBaseDonnees})
      : _serviceBaseDonnees =
            serviceBaseDonnees ?? ServiceBaseDonnees.instance;

  static const String _tableFestival = 'festival';
  static const String _tableRegion = 'region';
  static const String _tableFavori = 'favori';

  final ServiceBaseDonnees _serviceBaseDonnees;

  Database get _base => _serviceBaseDonnees.baseDonnees;

  Future<bool> existeFestivalValide() async {
    final resultats = await _base.query(
      _tableFestival,
      columns: ['id'],
      where: 'statut = ?',
      whereArgs: [StatutFestival.valide.valeur],
      limit: 1,
    );
    return resultats.isNotEmpty;
  }

  Future<List<Festival>> rechercher({
    required String terme,
    int? idCategorie,
  }) async {
    final motif = '%${terme.trim()}%';
    final conditions = <String>[
      'f.statut = ?',
      '''(
        f.nom LIKE ? OR
        IFNULL(f.description, '') LIKE ? OR
        f.lieu LIKE ? OR
        r.nom LIKE ?
      )''',
    ];
    final arguments = <Object?>[
      StatutFestival.valide.valeur,
      motif,
      motif,
      motif,
      motif,
    ];

    if (idCategorie != null) {
      conditions.add('f.id_categorie = ?');
      arguments.add(idCategorie);
    }

    final resultats = await _base.rawQuery(
      '''
      SELECT DISTINCT f.*
      FROM $_tableFestival f
      INNER JOIN $_tableRegion r ON f.id_region = r.id
      WHERE ${conditions.join(' AND ')}
      ORDER BY f.date_debut ASC
      ''',
      arguments,
    );

    return _mapperFestivals(resultats);
  }

  Future<List<Festival>> listerFestivalsAVenir({
    int limite = 10,
    int? idCategorie,
  }) async {
    final debutJour = _debutJourIso();
    final conditions = <String>[
      'statut = ?',
      'date_debut >= ?',
    ];
    final arguments = <Object?>[
      StatutFestival.valide.valeur,
      debutJour,
    ];

    if (idCategorie != null) {
      conditions.add('id_categorie = ?');
      arguments.add(idCategorie);
    }

    final resultats = await _base.query(
      _tableFestival,
      where: conditions.join(' AND '),
      whereArgs: arguments,
      orderBy: 'date_debut ASC',
      limit: limite,
    );

    return _mapperFestivals(resultats);
  }

  Future<List<ResultatFestivalPopulaire>> listerFestivalsPopulaires({
    int limite = 10,
    int? idCategorie,
  }) async {
    final conditions = <String>['f.statut = ?'];
    final arguments = <Object?>[StatutFestival.valide.valeur];

    if (idCategorie != null) {
      conditions.add('f.id_categorie = ?');
      arguments.add(idCategorie);
    }

    arguments.add(limite);

    final resultats = await _base.rawQuery(
      '''
      SELECT f.*, COUNT(fav.id) AS nb_favoris
      FROM $_tableFestival f
      INNER JOIN $_tableFavori fav ON fav.id_festival = f.id
      WHERE ${conditions.join(' AND ')}
      GROUP BY f.id
      ORDER BY nb_favoris DESC, f.date_debut ASC
      LIMIT ?
      ''',
      arguments,
    );

    return resultats.map((ligne) {
      final nombreFavoris = ligne['nb_favoris'] as int;
      return ResultatFestivalPopulaire(
        festival: _mapperFestival(ligne),
        nombreFavoris: nombreFavoris,
      );
    }).toList();
  }

  Future<Festival?> obtenirFestivalVedette({int? idCategorie}) async {
    final debutJour = _debutJourIso();
    final conditions = <String>[
      'statut = ?',
      'date_debut >= ?',
    ];
    final arguments = <Object?>[
      StatutFestival.valide.valeur,
      debutJour,
    ];

    if (idCategorie != null) {
      conditions.add('id_categorie = ?');
      arguments.add(idCategorie);
    }

    final resultats = await _base.query(
      _tableFestival,
      where: conditions.join(' AND '),
      whereArgs: arguments,
      orderBy: 'date_debut ASC',
      limit: 1,
    );

    if (resultats.isEmpty) {
      return null;
    }

    return Festival.fromMap(resultats.first);
  }

  Future<List<Festival>> listerParCategorie({
    required int idCategorie,
    int limite = 20,
  }) async {
    final resultats = await _base.query(
      _tableFestival,
      where: 'statut = ? AND id_categorie = ?',
      whereArgs: [StatutFestival.valide.valeur, idCategorie],
      orderBy: 'date_debut ASC',
      limit: limite,
    );

    return _mapperFestivals(resultats);
  }

  String _debutJourIso() {
    final maintenant = DateTime.now();
    final debut = DateTime(
      maintenant.year,
      maintenant.month,
      maintenant.day,
    );
    return debut.toIso8601String();
  }

  List<Festival> _mapperFestivals(List<Map<String, Object?>> resultats) {
    return resultats.map(_mapperFestival).toList();
  }

  Festival _mapperFestival(Map<String, Object?> ligne) {
    final donnees = Map<String, dynamic>.from(ligne);
    donnees.remove('nb_favoris');
    return Festival.fromMap(donnees);
  }
}
