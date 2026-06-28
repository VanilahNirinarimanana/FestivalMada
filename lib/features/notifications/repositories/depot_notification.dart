import 'package:sqflite/sqflite.dart';

import 'package:festivalmada/shared/database/service_base_donnees.dart';
import 'package:festivalmada/shared/models/notification_utilisateur.dart';

class DepotNotification {
  DepotNotification({ServiceBaseDonnees? serviceBaseDonnees})
      : _serviceBaseDonnees =
            serviceBaseDonnees ?? ServiceBaseDonnees.instance;

  static const String _table = 'notification';

  final ServiceBaseDonnees _serviceBaseDonnees;

  Database get _base => _serviceBaseDonnees.baseDonnees;

  Future<NotificationUtilisateur> ajouter(
    NotificationUtilisateur notification,
  ) async {
    final id = await _base.insert(_table, notification.toMap()..remove('id'));
    return notification.copyWith(id: id);
  }

  Future<List<NotificationUtilisateur>> obtenirParUtilisateur(
    int idUtilisateur,
  ) async {
    final resultats = await _base.query(
      _table,
      where: 'id_utilisateur = ?',
      whereArgs: [idUtilisateur],
      orderBy: 'date_creation DESC',
    );
    return resultats.map(NotificationUtilisateur.fromMap).toList();
  }

  Future<int> compterNonLues(int idUtilisateur) async {
    final resultat = await _base.rawQuery(
      '''
      SELECT COUNT(*) AS total
      FROM $_table
      WHERE id_utilisateur = ? AND lu = 0
      ''',
      [idUtilisateur],
    );
    return Sqflite.firstIntValue(resultat) ?? 0;
  }

  Future<void> marquerCommeLu(int id, int idUtilisateur) async {
    await _base.update(
      _table,
      {'lu': 1},
      where: 'id = ? AND id_utilisateur = ?',
      whereArgs: [id, idUtilisateur],
    );
  }

  Future<void> marquerToutesCommeLues(int idUtilisateur) async {
    await _base.update(
      _table,
      {'lu': 1},
      where: 'id_utilisateur = ? AND lu = 0',
      whereArgs: [idUtilisateur],
    );
  }

  Future<void> supprimer(int id, int idUtilisateur) async {
    await _base.delete(
      _table,
      where: 'id = ? AND id_utilisateur = ?',
      whereArgs: [id, idUtilisateur],
    );
  }

  Future<void> supprimerParUtilisateur(int idUtilisateur) async {
    await _base.delete(
      _table,
      where: 'id_utilisateur = ?',
      whereArgs: [idUtilisateur],
    );
  }
}
