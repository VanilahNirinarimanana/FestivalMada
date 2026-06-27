import 'package:sqflite/sqflite.dart';

import 'package:festivalmada/shared/database/service_base_donnees.dart';
import 'package:festivalmada/shared/models/festival.dart';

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
  }) async {
    final conditions = <String>[];
    final arguments = <Object?>[];

    if (terme != null && terme.trim().isNotEmpty) {
      final motif = '%${terme.trim()}%';
      conditions.add(
        '(nom LIKE ? OR lieu LIKE ? OR IFNULL(description, \'\') LIKE ?)',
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
}
