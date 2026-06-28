import 'package:sqflite/sqflite.dart';

import 'package:festivalmada/shared/database/service_base_donnees.dart';
import 'package:festivalmada/shared/models/festival.dart';
import 'package:festivalmada/shared/models/utilisateur.dart';
import 'package:festivalmada/shared/utils/enumerations.dart';

class DepotProfil {
  DepotProfil({ServiceBaseDonnees? serviceBaseDonnees})
      : _serviceBaseDonnees =
            serviceBaseDonnees ?? ServiceBaseDonnees.instance;

  static const String _tableUtilisateur = 'utilisateur';
  static const String _tableFestival = 'festival';
  static const String _tableFavori = 'favori';

  final ServiceBaseDonnees _serviceBaseDonnees;

  Database get _base => _serviceBaseDonnees.baseDonnees;

  Future<Utilisateur?> obtenirParId(int id) async {
    final resultats = await _base.query(
      _tableUtilisateur,
      where: 'id = ?',
      whereArgs: [id],
    );
    if (resultats.isEmpty) {
      return null;
    }
    return Utilisateur.fromMap(resultats.first);
  }

  Future<Utilisateur?> obtenirParEmail(String email) async {
    final resultats = await _base.query(
      _tableUtilisateur,
      where: 'LOWER(email) = ?',
      whereArgs: [email.toLowerCase()],
    );
    if (resultats.isEmpty) {
      return null;
    }
    return Utilisateur.fromMap(resultats.first);
  }

  Future<Utilisateur> modifier(Utilisateur utilisateur) async {
    final donnees = Map<String, dynamic>.from(utilisateur.toMap())
      ..remove('id');
    await _base.update(
      _tableUtilisateur,
      donnees,
      where: 'id = ?',
      whereArgs: [utilisateur.id],
    );
    return utilisateur;
  }

  Future<void> supprimer(int id) async {
    await _base.delete(
      _tableUtilisateur,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> supprimerFavorisUtilisateur(int idUtilisateur) async {
    await _base.delete(
      _tableFavori,
      where: 'id_utilisateur = ?',
      whereArgs: [idUtilisateur],
    );
  }

  Future<int> compterFestivalsOrganisateur(int idOrganisateur) async {
    final resultat = await _base.rawQuery(
      '''
      SELECT COUNT(*) AS total
      FROM $_tableFestival
      WHERE id_organisateur = ?
      ''',
      [idOrganisateur],
    );
    return Sqflite.firstIntValue(resultat) ?? 0;
  }

  Future<int> compterFestivalsOrganisateurParStatut({
    required int idOrganisateur,
    required StatutFestival statut,
  }) async {
    final resultat = await _base.rawQuery(
      '''
      SELECT COUNT(*) AS total
      FROM $_tableFestival
      WHERE id_organisateur = ? AND statut = ?
      ''',
      [idOrganisateur, statut.valeur],
    );
    return Sqflite.firstIntValue(resultat) ?? 0;
  }

  Future<int> compterFavorisUtilisateur(int idUtilisateur) async {
    final resultat = await _base.rawQuery(
      '''
      SELECT COUNT(*) AS total
      FROM $_tableFavori
      WHERE id_utilisateur = ?
      ''',
      [idUtilisateur],
    );
    return Sqflite.firstIntValue(resultat) ?? 0;
  }

  Future<int> compterUtilisateurs() async {
    final resultat = await _base.rawQuery(
      'SELECT COUNT(*) AS total FROM $_tableUtilisateur',
    );
    return Sqflite.firstIntValue(resultat) ?? 0;
  }

  Future<int> compterFestivalsEnAttente() async {
    final resultat = await _base.rawQuery(
      '''
      SELECT COUNT(*) AS total
      FROM $_tableFestival
      WHERE statut = ?
      ''',
      [StatutFestival.enAttente.valeur],
    );
    return Sqflite.firstIntValue(resultat) ?? 0;
  }

  Future<int> compterFestivalsTotal() async {
    final resultat = await _base.rawQuery(
      'SELECT COUNT(*) AS total FROM $_tableFestival',
    );
    return Sqflite.firstIntValue(resultat) ?? 0;
  }

  Future<List<Utilisateur>> listerUtilisateurs() async {
    final resultats = await _base.query(
      _tableUtilisateur,
      orderBy: 'date_creation DESC',
    );
    return resultats.map(Utilisateur.fromMap).toList();
  }

  Future<List<Festival>> listerFestivalsEnAttente() async {
    final resultats = await _base.query(
      _tableFestival,
      where: 'statut = ?',
      whereArgs: [StatutFestival.enAttente.valeur],
      orderBy: 'date_creation DESC',
    );
    return resultats.map(Festival.fromMap).toList();
  }

  Future<Festival?> obtenirFestivalParId(int idFestival) async {
    final resultats = await _base.query(
      _tableFestival,
      where: 'id = ?',
      whereArgs: [idFestival],
    );
    if (resultats.isEmpty) {
      return null;
    }
    return Festival.fromMap(resultats.first);
  }

  Future<List<Festival>> listerFestivalsOrganisateur(int idOrganisateur) async {
    final resultats = await _base.query(
      _tableFestival,
      where: 'id_organisateur = ?',
      whereArgs: [idOrganisateur],
      orderBy: 'date_debut DESC',
    );
    return resultats.map(Festival.fromMap).toList();
  }

  Future<void> mettreAJourStatutFestival({
    required int idFestival,
    required StatutFestival statut,
    String? motifRefus,
  }) async {
    await _base.update(
      _tableFestival,
      {
        'statut': statut.valeur,
        'date_modification': DateTime.now().toIso8601String(),
        'motif_refus': motifRefus,
      },
      where: 'id = ?',
      whereArgs: [idFestival],
    );
  }

  Future<List<Utilisateur>> listerDemandesOrganisateur() async {
    final resultats = await _base.query(
      _tableUtilisateur,
      where: 'role_demande = ?',
      whereArgs: [RoleUtilisateur.organisateur.valeur],
      orderBy: 'date_creation DESC',
    );
    return resultats.map(Utilisateur.fromMap).toList();
  }

  Future<int> compterDemandesOrganisateurEnAttente() async {
    final resultat = await _base.rawQuery(
      '''
      SELECT COUNT(*) AS total
      FROM $_tableUtilisateur
      WHERE statut_demande_organisateur = ?
      ''',
      [StatutDemandeOrganisateur.enAttente.valeur],
    );
    return Sqflite.firstIntValue(resultat) ?? 0;
  }
}
