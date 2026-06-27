import 'package:sqflite/sqflite.dart';

import 'package:festivalmada/shared/database/service_base_donnees.dart';
import 'package:festivalmada/shared/models/categorie.dart';

class DepotCategorie {
  DepotCategorie({ServiceBaseDonnees? serviceBaseDonnees})
      : _serviceBaseDonnees =
            serviceBaseDonnees ?? ServiceBaseDonnees.instance;

  static const String _nomTable = 'categorie';

  final ServiceBaseDonnees _serviceBaseDonnees;

  Database get _base => _serviceBaseDonnees.baseDonnees;

  Future<Categorie> ajouter(Categorie categorie) async {
    final donnees = Map<String, dynamic>.from(categorie.toMap())..remove('id');
    final id = await _base.insert(_nomTable, donnees);
    return categorie.copyWith(id: id);
  }

  Future<Categorie> modifier(Categorie categorie) async {
    final donnees = Map<String, dynamic>.from(categorie.toMap())..remove('id');
    await _base.update(
      _nomTable,
      donnees,
      where: 'id = ?',
      whereArgs: [categorie.id],
    );
    return categorie;
  }

  Future<void> supprimer(int id) async {
    await _base.delete(
      _nomTable,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<Categorie?> obtenirParId(int id) async {
    final resultats = await _base.query(
      _nomTable,
      where: 'id = ?',
      whereArgs: [id],
    );
    if (resultats.isEmpty) {
      return null;
    }
    return Categorie.fromMap(resultats.first);
  }

  Future<List<Categorie>> obtenirTous() async {
    final resultats = await _base.query(_nomTable);
    return resultats.map(Categorie.fromMap).toList();
  }
}
