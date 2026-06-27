import 'package:sqflite/sqflite.dart';

import 'donnees_reference.dart';

class Migrations {
  Migrations._();

  static Future<void> onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  static Future<void> onCreate(Database db, int version) async {
    await _creerTablesVersion1(db);
    await insererDonneesReferencesSiAbsentes(db);
  }

  static Future<void> onUpgrade(
    Database db,
    int ancienneVersion,
    int nouvelleVersion,
  ) async {
    for (var version = ancienneVersion + 1;
        version <= nouvelleVersion;
        version++) {
      await _migrerVersVersion(db, version);
    }
  }

  static Future<void> onOpen(Database db) async {
    await insererDonneesReferencesSiAbsentes(db);
  }

  static Future<void> insererDonneesReferencesSiAbsentes(Database db) async {
    for (final region in DonneesReference.regions) {
      await db.rawInsert(
        'INSERT INTO region (nom, description) '
        'SELECT ?, ? '
        'WHERE NOT EXISTS (SELECT 1 FROM region WHERE nom = ?)',
        [region['nom'], region['description'], region['nom']],
      );
    }

    for (final categorie in DonneesReference.categories) {
      await db.rawInsert(
        'INSERT INTO categorie (nom, description) '
        'SELECT ?, ? '
        'WHERE NOT EXISTS (SELECT 1 FROM categorie WHERE nom = ?)',
        [categorie['nom'], categorie['description'], categorie['nom']],
      );
    }
  }

  static Future<void> _migrerVersVersion(Database db, int version) async {
    switch (version) {
      case 1:
        await _creerTablesVersion1(db);
        await insererDonneesReferencesSiAbsentes(db);
    }
  }

  static Future<void> _creerTablesVersion1(Database db) async {
    await _creerTableUtilisateur(db);
    await _creerTableRegion(db);
    await _creerTableCategorie(db);
    await _creerTableFestival(db);
    await _creerTableProgramme(db);
    await _creerTableFavori(db);
  }

  static Future<void> _creerTableUtilisateur(Database db) async {
    await db.execute('''
      CREATE TABLE utilisateur (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nom TEXT NOT NULL,
        prenom TEXT NOT NULL,
        email TEXT UNIQUE NOT NULL,
        mot_de_passe TEXT NOT NULL,
        role TEXT NOT NULL,
        date_creation TEXT NOT NULL
      )
    ''');
  }

  static Future<void> _creerTableRegion(Database db) async {
    await db.execute('''
      CREATE TABLE region (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nom TEXT NOT NULL,
        description TEXT
      )
    ''');
  }

  static Future<void> _creerTableCategorie(Database db) async {
    await db.execute('''
      CREATE TABLE categorie (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nom TEXT NOT NULL,
        description TEXT
      )
    ''');
  }

  static Future<void> _creerTableFestival(Database db) async {
    await db.execute('''
      CREATE TABLE festival (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nom TEXT NOT NULL,
        description TEXT,
        date_debut TEXT NOT NULL,
        date_fin TEXT NOT NULL,
        lieu TEXT NOT NULL,
        image TEXT,
        statut TEXT NOT NULL,
        id_region INTEGER NOT NULL,
        id_categorie INTEGER NOT NULL,
        id_organisateur INTEGER NOT NULL,
        date_creation TEXT NOT NULL,
        date_modification TEXT,
        FOREIGN KEY (id_region) REFERENCES region (id),
        FOREIGN KEY (id_categorie) REFERENCES categorie (id),
        FOREIGN KEY (id_organisateur) REFERENCES utilisateur (id)
      )
    ''');
  }

  static Future<void> _creerTableProgramme(Database db) async {
    await db.execute('''
      CREATE TABLE programme (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        titre TEXT NOT NULL,
        description TEXT,
        heure_debut TEXT NOT NULL,
        heure_fin TEXT NOT NULL,
        id_festival INTEGER NOT NULL,
        FOREIGN KEY (id_festival) REFERENCES festival (id)
      )
    ''');
  }

  static Future<void> _creerTableFavori(Database db) async {
    await db.execute('''
      CREATE TABLE favori (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        id_utilisateur INTEGER NOT NULL,
        id_festival INTEGER NOT NULL,
        date_ajout TEXT NOT NULL,
        FOREIGN KEY (id_utilisateur) REFERENCES utilisateur (id),
        FOREIGN KEY (id_festival) REFERENCES festival (id)
      )
    ''');
  }
}
