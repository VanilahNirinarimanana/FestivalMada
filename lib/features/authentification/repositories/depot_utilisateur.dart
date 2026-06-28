import 'package:sqflite/sqflite.dart';

import 'package:festivalmada/shared/database/service_base_donnees.dart';
import 'package:festivalmada/shared/models/utilisateur.dart';

class DepotUtilisateur {
  DepotUtilisateur({ServiceBaseDonnees? serviceBaseDonnees})
      : _serviceBaseDonnees =
            serviceBaseDonnees ?? ServiceBaseDonnees.instance;

  static const String _nomTable = 'utilisateur';

  final ServiceBaseDonnees _serviceBaseDonnees;

  Database get _base => _serviceBaseDonnees.baseDonnees;

  Future<Utilisateur> ajouter(Utilisateur utilisateur) async {
    final donnees = Map<String, dynamic>.from(utilisateur.toMap())
      ..remove('id');
    final id = await _base.insert(_nomTable, donnees);
    return utilisateur.copyWith(id: id);
  }

  Future<Utilisateur> modifier(Utilisateur utilisateur) async {
    final donnees = Map<String, dynamic>.from(utilisateur.toMap())
      ..remove('id');
    await _base.update(
      _nomTable,
      donnees,
      where: 'id = ?',
      whereArgs: [utilisateur.id],
    );
    return utilisateur;
  }

  Future<void> supprimer(int id) async {
    await _base.delete(
      _nomTable,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<Utilisateur?> obtenirParId(int id) async {
    final resultats = await _base.query(
      _nomTable,
      where: 'id = ?',
      whereArgs: [id],
    );
    if (resultats.isEmpty) {
      return null;
    }
    return Utilisateur.fromMap(resultats.first);
  }

  Future<List<Utilisateur>> obtenirTous() async {
    final resultats = await _base.query(_nomTable);
    return resultats.map(Utilisateur.fromMap).toList();
  }

  Future<Map<int, String>> obtenirNomsParIds(Set<int> ids) async {
    if (ids.isEmpty) {
      return {};
    }

    final idListe = ids.toList(growable: false);
    final placeholders = List.filled(idListe.length, '?').join(', ');
    final resultats = await _base.rawQuery(
      'SELECT id, prenom, nom FROM $_nomTable WHERE id IN ($placeholders)',
      idListe,
    );

    return {
      for (final ligne in resultats)
        ligne['id'] as int: '${ligne['prenom']} ${ligne['nom']}'.trim(),
    };
  }
}
