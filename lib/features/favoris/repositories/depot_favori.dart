import 'package:sqflite/sqflite.dart';

import 'package:festivalmada/shared/database/service_base_donnees.dart';
import 'package:festivalmada/shared/models/favori.dart';

class DepotFavori {
  DepotFavori({ServiceBaseDonnees? serviceBaseDonnees})
      : _serviceBaseDonnees =
            serviceBaseDonnees ?? ServiceBaseDonnees.instance;

  static const String _nomTable = 'favori';

  final ServiceBaseDonnees _serviceBaseDonnees;

  Database get _base => _serviceBaseDonnees.baseDonnees;

  Future<Favori> ajouter(Favori favori) async {
    final donnees = Map<String, dynamic>.from(favori.toMap())..remove('id');
    final id = await _base.insert(_nomTable, donnees);
    return favori.copyWith(id: id);
  }

  Future<Favori> modifier(Favori favori) async {
    final donnees = Map<String, dynamic>.from(favori.toMap())..remove('id');
    await _base.update(
      _nomTable,
      donnees,
      where: 'id = ?',
      whereArgs: [favori.id],
    );
    return favori;
  }

  Future<void> supprimer(int id) async {
    await _base.delete(
      _nomTable,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<Favori?> obtenirParId(int id) async {
    final resultats = await _base.query(
      _nomTable,
      where: 'id = ?',
      whereArgs: [id],
    );
    if (resultats.isEmpty) {
      return null;
    }
    return Favori.fromMap(resultats.first);
  }

  Future<List<Favori>> obtenirTous() async {
    final resultats = await _base.query(
      _nomTable,
      orderBy: 'date_ajout DESC',
    );
    return resultats.map(Favori.fromMap).toList();
  }

  Future<List<Favori>> obtenirParUtilisateur(int idUtilisateur) async {
    final resultats = await _base.query(
      _nomTable,
      where: 'id_utilisateur = ?',
      whereArgs: [idUtilisateur],
      orderBy: 'date_ajout DESC',
    );
    return resultats.map(Favori.fromMap).toList();
  }

  Future<Favori?> obtenirParUtilisateurEtFestival({
    required int idUtilisateur,
    required int idFestival,
  }) async {
    final resultats = await _base.query(
      _nomTable,
      where: 'id_utilisateur = ? AND id_festival = ?',
      whereArgs: [idUtilisateur, idFestival],
      limit: 1,
    );
    if (resultats.isEmpty) {
      return null;
    }
    return Favori.fromMap(resultats.first);
  }

  Future<bool> existe({
    required int idUtilisateur,
    required int idFestival,
  }) async {
    final favori = await obtenirParUtilisateurEtFestival(
      idUtilisateur: idUtilisateur,
      idFestival: idFestival,
    );
    return favori != null;
  }

  Future<void> supprimerParUtilisateurEtFestival({
    required int idUtilisateur,
    required int idFestival,
  }) async {
    await _base.delete(
      _nomTable,
      where: 'id_utilisateur = ? AND id_festival = ?',
      whereArgs: [idUtilisateur, idFestival],
    );
  }
}
