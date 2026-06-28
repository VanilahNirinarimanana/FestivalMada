import 'package:sqflite/sqflite.dart';

import 'package:festivalmada/shared/database/service_base_donnees.dart';
import 'package:festivalmada/shared/models/festival.dart';
import 'package:festivalmada/shared/utils/enumerations.dart';

class DepotFestival {
  DepotFestival({ServiceBaseDonnees? serviceBaseDonnees})
      : _serviceBaseDonnees =
            serviceBaseDonnees ?? ServiceBaseDonnees.instance;

  static const String _nomTable = 'festival';

  final ServiceBaseDonnees _serviceBaseDonnees;

  Database get _base => _serviceBaseDonnees.baseDonnees;

  Future<Festival> ajouter(Festival festival) async {
    final donnees = Map<String, dynamic>.from(festival.toMap())..remove('id');
    final id = await _base.insert(_nomTable, donnees);
    return festival.copyWith(id: id);
  }

  Future<Festival> modifier(Festival festival) async {
    final donnees = Map<String, dynamic>.from(festival.toMap())..remove('id');
    await _base.update(
      _nomTable,
      donnees,
      where: 'id = ?',
      whereArgs: [festival.id],
    );
    return festival;
  }

  Future<void> supprimer(int id) async {
    await _base.delete(
      _nomTable,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<Festival?> obtenirParId(int id) async {
    final resultats = await _base.query(
      _nomTable,
      where: 'id = ?',
      whereArgs: [id],
    );
    if (resultats.isEmpty) {
      return null;
    }
    return Festival.fromMap(resultats.first);
  }

  Future<List<Festival>> obtenirTous() async {
    final resultats = await _base.query(
      _nomTable,
      orderBy: 'date_debut ASC',
    );
    return resultats.map(Festival.fromMap).toList();
  }

  Future<List<Festival>> listerAvecFiltres({
    String? terme,
    int? idRegion,
    int? idCategorie,
    StatutFestival? statut = StatutFestival.valide,
  }) async {
    final conditions = <String>[];
    final arguments = <Object?>[];

    if (statut != null) {
      conditions.add('statut = ?');
      arguments.add(statut.valeur);
    }

    if (terme != null && terme.trim().isNotEmpty) {
      final motif = '%${_echapperMotifLike(terme.trim())}%';
      conditions.add(
        '(nom LIKE ? ESCAPE \'\\\' OR lieu LIKE ? ESCAPE \'\\\' OR IFNULL(description, \'\') LIKE ? ESCAPE \'\\\')',
      );
      arguments.addAll([motif, motif, motif]);
    }

    if (idRegion != null) {
      conditions.add('id_region = ?');
      arguments.add(idRegion);
    }

    if (idCategorie != null) {
      conditions.add('id_categorie = ?');
      arguments.add(idCategorie);
    }

    final resultats = await _base.query(
      _nomTable,
      where: conditions.isEmpty ? null : conditions.join(' AND '),
      whereArgs: arguments.isEmpty ? null : arguments,
      orderBy: 'date_debut ASC',
    );
    return resultats.map(Festival.fromMap).toList();
  }

  /// Festivals validés pour tous, plus les festivals non validés de l'organisateur.
  Future<List<Festival>> listerCatalogue({int? idOrganisateur}) async {
    if (idOrganisateur == null) {
      return listerAvecFiltres(statut: StatutFestival.valide);
    }

    final resultats = await _base.query(
      _nomTable,
      where: 'statut = ? OR (id_organisateur = ? AND statut != ?)',
      whereArgs: [
        StatutFestival.valide.valeur,
        idOrganisateur,
        StatutFestival.valide.valeur,
      ],
      orderBy: 'date_debut ASC',
    );
    return resultats.map(Festival.fromMap).toList();
  }

  Future<bool> existeParNomEtOrganisateur({
    required String nom,
    required int idOrganisateur,
    int? idExclu,
  }) async {
    final festival = await obtenirParNomEtOrganisateur(
      nom: nom,
      idOrganisateur: idOrganisateur,
      idExclu: idExclu,
    );
    return festival != null;
  }

  Future<Festival?> obtenirParNomEtOrganisateur({
    required String nom,
    required int idOrganisateur,
    int? idExclu,
  }) async {
    final conditions = <String>['LOWER(nom) = ?', 'id_organisateur = ?'];
    final arguments = <Object?>[nom.trim().toLowerCase(), idOrganisateur];

    if (idExclu != null) {
      conditions.add('id != ?');
      arguments.add(idExclu);
    }

    final resultats = await _base.query(
      _nomTable,
      where: conditions.join(' AND '),
      whereArgs: arguments,
      limit: 1,
    );
    if (resultats.isEmpty) {
      return null;
    }
    return Festival.fromMap(resultats.first);
  }

  String _echapperMotifLike(String valeur) {
    return valeur
        .replaceAll('\\', '\\\\')
        .replaceAll('%', '\\%')
        .replaceAll('_', '\\_');
  }
}
