import 'package:sqflite/sqflite.dart';

import 'package:festivalmada/shared/database/service_base_donnees.dart';
import 'package:festivalmada/shared/models/region.dart';

class DepotRegion {
  DepotRegion({ServiceBaseDonnees? serviceBaseDonnees})
      : _serviceBaseDonnees =
            serviceBaseDonnees ?? ServiceBaseDonnees.instance;

  static const String _nomTable = 'region';

  final ServiceBaseDonnees _serviceBaseDonnees;

  Database get _base => _serviceBaseDonnees.baseDonnees;

  Future<Region> ajouter(Region region) async {
    final donnees = Map<String, dynamic>.from(region.toMap())..remove('id');
    final id = await _base.insert(_nomTable, donnees);
    return region.copyWith(id: id);
  }

  Future<Region> modifier(Region region) async {
    final donnees = Map<String, dynamic>.from(region.toMap())..remove('id');
    await _base.update(
      _nomTable,
      donnees,
      where: 'id = ?',
      whereArgs: [region.id],
    );
    return region;
  }

  Future<void> supprimer(int id) async {
    await _base.delete(
      _nomTable,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<Region?> obtenirParId(int id) async {
    final resultats = await _base.query(
      _nomTable,
      where: 'id = ?',
      whereArgs: [id],
    );
    if (resultats.isEmpty) {
      return null;
    }
    return Region.fromMap(resultats.first);
  }

  Future<List<Region>> obtenirTous() async {
    final resultats = await _base.query(_nomTable);
    return resultats.map(Region.fromMap).toList();
  }
}
