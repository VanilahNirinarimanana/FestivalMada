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
    final resultats = await _base.query(_nomTable);
    return resultats.map(Festival.fromMap).toList();
  }
}
