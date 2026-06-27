import 'package:sqflite/sqflite.dart';

import 'package:festivalmada/shared/database/service_base_donnees.dart';
import 'package:festivalmada/shared/models/programme.dart';

class DepotProgramme {
  DepotProgramme({ServiceBaseDonnees? serviceBaseDonnees})
      : _serviceBaseDonnees =
            serviceBaseDonnees ?? ServiceBaseDonnees.instance;

  static const String _nomTable = 'programme';

  final ServiceBaseDonnees _serviceBaseDonnees;

  Database get _base => _serviceBaseDonnees.baseDonnees;

  Future<Programme> ajouter(Programme programme) async {
    final donnees = Map<String, dynamic>.from(programme.toMap())..remove('id');
    final id = await _base.insert(_nomTable, donnees);
    return programme.copyWith(id: id);
  }

  Future<Programme> modifier(Programme programme) async {
    final donnees = Map<String, dynamic>.from(programme.toMap())..remove('id');
    await _base.update(
      _nomTable,
      donnees,
      where: 'id = ?',
      whereArgs: [programme.id],
    );
    return programme;
  }

  Future<void> supprimer(int id) async {
    await _base.delete(
      _nomTable,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<Programme?> obtenirParId(int id) async {
    final resultats = await _base.query(
      _nomTable,
      where: 'id = ?',
      whereArgs: [id],
    );
    if (resultats.isEmpty) {
      return null;
    }
    return Programme.fromMap(resultats.first);
  }

  Future<List<Programme>> obtenirTous() async {
    final resultats = await _base.query(
      _nomTable,
      orderBy: 'heure_debut ASC',
    );
    return resultats.map(Programme.fromMap).toList();
  }

  Future<List<Programme>> obtenirParFestival(int idFestival) async {
    final resultats = await _base.query(
      _nomTable,
      where: 'id_festival = ?',
      whereArgs: [idFestival],
      orderBy: 'heure_debut ASC',
    );
    return resultats.map(Programme.fromMap).toList();
  }
}
