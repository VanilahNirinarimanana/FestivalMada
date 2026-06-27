import 'package:sqflite/sqflite.dart';

import 'package:festivalmada/shared/database/service_base_donnees.dart';
import 'package:festivalmada/shared/models/utilisateur.dart';

class DepotAuthentification {
  DepotAuthentification({ServiceBaseDonnees? serviceBaseDonnees})
      : _serviceBaseDonnees =
            serviceBaseDonnees ?? ServiceBaseDonnees.instance;

  static const String _nomTable = 'utilisateur';

  final ServiceBaseDonnees _serviceBaseDonnees;

  Database get _base => _serviceBaseDonnees.baseDonnees;

  Future<Utilisateur> creerCompte(Utilisateur utilisateur) async {
    final donnees = Map<String, dynamic>.from(utilisateur.toMap())
      ..remove('id');
    final id = await _base.insert(_nomTable, donnees);
    return utilisateur.copyWith(id: id);
  }

  Future<Utilisateur> connexion(String email, String motDePasseHashe) async {
    final utilisateur = await obtenirParEmail(email);
    if (utilisateur == null || utilisateur.motDePasse != motDePasseHashe) {
      throw ArgumentError('Email ou mot de passe incorrect.');
    }
    return utilisateur;
  }

  Future<Utilisateur?> obtenirParEmail(String email) async {
    final resultats = await _base.query(
      _nomTable,
      where: 'LOWER(email) = ?',
      whereArgs: [email.toLowerCase()],
    );
    if (resultats.isEmpty) {
      return null;
    }
    return Utilisateur.fromMap(resultats.first);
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

  Future<bool> emailExiste(String email) async {
    final utilisateur = await obtenirParEmail(email);
    return utilisateur != null;
  }
}
