import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'base_donnees.dart';
import 'migrations.dart';

class ServiceBaseDonnees {
  ServiceBaseDonnees._();

  static final ServiceBaseDonnees instance = ServiceBaseDonnees._();

  Database? _baseDonnees;

  Database get baseDonnees {
    final base = _baseDonnees;
    if (base == null) {
      throw StateError('La base de données n\'est pas initialisée.');
    }
    return base;
  }

  Future<void> initialiser({String? cheminPersonnalise}) async {
    if (_baseDonnees != null) {
      return;
    }

    final chemin = cheminPersonnalise ?? await _obtenirCheminBase();

    _baseDonnees = await openDatabase(
      chemin,
      version: BaseDonnees.version,
      onConfigure: Migrations.onConfigure,
      onCreate: Migrations.onCreate,
      onUpgrade: Migrations.onUpgrade,
      onOpen: Migrations.onOpen,
    );
  }

  Future<void> fermer() async {
    await _baseDonnees?.close();
    _baseDonnees = null;
  }

  Future<String> _obtenirCheminBase() async {
    final repertoire = await getDatabasesPath();
    return join(repertoire, BaseDonnees.nomFichier);
  }
}
