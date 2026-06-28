import 'package:sqflite/sqflite.dart';

import 'package:festivalmada/features/authentification/services/securite_mot_de_passe.dart';
import 'package:festivalmada/shared/utils/enumerations.dart';
import 'donnees_reference.dart';

class Migrations {
  Migrations._();

  static Future<void> onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  static Future<void> onCreate(Database db, int version) async {
    await _creerTablesVersion1(db);
    await insererDonneesReferencesSiAbsentes(db);
    await insererAdministrateurParDefautSiAbsent(db);
    await promouvoirOrganisateurDreamFestival(db);
    await reinitialiserMotDePasseOrganisateurFestivalOrg(db);
    await configurerOrganisateurMadagascarCulture(db);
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
    await insererAdministrateurParDefautSiAbsent(db);
    await promouvoirOrganisateurDreamFestival(db);
    await reinitialiserMotDePasseOrganisateurFestivalOrg(db);
    await configurerOrganisateurMadagascarCulture(db);
  }

  /// Promeut le compte « Dream Festival » en organisateur s'il existe encore en visiteur.
  static Future<void> promouvoirOrganisateurDreamFestival(Database db) async {
    final prenom = DonneesReference.prenomOrganisateurDreamFestival.toLowerCase();
    final nom = DonneesReference.nomOrganisateurDreamFestival.toLowerCase();
    final libelleComplet = '$prenom $nom';

    await db.rawUpdate(
      '''
      UPDATE utilisateur
      SET role = ?
      WHERE role = ?
        AND (
          (LOWER(TRIM(prenom)) = ? AND LOWER(TRIM(nom)) = ?)
          OR LOWER(TRIM(nom || ' ' || prenom)) = ?
          OR LOWER(TRIM(prenom || ' ' || nom)) = ?
          OR LOWER(TRIM(nom)) = ?
        )
      ''',
      [
        RoleUtilisateur.organisateur.valeur,
        RoleUtilisateur.visiteur.valeur,
        prenom,
        nom,
        libelleComplet,
        libelleComplet,
        libelleComplet,
      ],
    );
  }

  /// Réinitialise le mot de passe du compte organisateur démo festival@org.com.
  static Future<void> reinitialiserMotDePasseOrganisateurFestivalOrg(
    Database db,
  ) async {
    final motDePasseHashe = SecuriteMotDePasse.hasher(
      DonneesReference.motDePasseOrganisateurFestivalOrg,
    );
    final emails = <String>{
      DonneesReference.emailOrganisateurFestivalOrg.toLowerCase(),
      'festival@org;com',
    };

    for (final email in emails) {
      await db.rawUpdate(
        'UPDATE utilisateur SET mot_de_passe = ? WHERE LOWER(email) = ?',
        [motDePasseHashe, email],
      );
    }
  }

  /// Crée ou met à jour le compte organisateur démo « Madagascar Culture ».
  static Future<void> configurerOrganisateurMadagascarCulture(Database db) async {
    final email =
        DonneesReference.emailOrganisateurMadagascarCulture.toLowerCase();
    final motDePasseHashe = SecuriteMotDePasse.hasher(
      DonneesReference.motDePasseOrganisateurMadagascarCulture,
    );
    final prenom =
        DonneesReference.prenomOrganisateurMadagascarCulture.toLowerCase();
    final nom = DonneesReference.nomOrganisateurMadagascarCulture.toLowerCase();
    final libelleComplet = '$prenom $nom';

    await db.rawUpdate(
      '''
      UPDATE utilisateur
      SET email = ?, mot_de_passe = ?, role = ?
      WHERE LOWER(TRIM(prenom)) = ? AND LOWER(TRIM(nom)) = ?
         OR LOWER(TRIM(prenom || ' ' || nom)) = ?
         OR LOWER(TRIM(nom || ' ' || prenom)) = ?
         OR LOWER(email) = ?
      ''',
      [
        email,
        motDePasseHashe,
        RoleUtilisateur.organisateur.valeur,
        prenom,
        nom,
        libelleComplet,
        libelleComplet,
        email,
      ],
    );

    await db.rawInsert(
      '''
      INSERT INTO utilisateur (
        nom, prenom, email, mot_de_passe, role, date_creation
      )
      SELECT ?, ?, ?, ?, ?, ?
      WHERE NOT EXISTS (
        SELECT 1 FROM utilisateur WHERE LOWER(email) = ?
      )
      ''',
      [
        DonneesReference.nomOrganisateurMadagascarCulture,
        DonneesReference.prenomOrganisateurMadagascarCulture,
        email,
        motDePasseHashe,
        RoleUtilisateur.organisateur.valeur,
        DateTime.now().toIso8601String(),
        email,
      ],
    );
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

  static Future<void> insererAdministrateurParDefautSiAbsent(Database db) async {
    final email = DonneesReference.emailAdministrateur.toLowerCase();
    final motDePasseHashe = SecuriteMotDePasse.hasher(
      DonneesReference.motDePasseAdministrateur,
    );

    await db.rawInsert(
      '''
      INSERT INTO utilisateur (
        nom, prenom, email, mot_de_passe, role, date_creation
      )
      SELECT ?, ?, ?, ?, ?, ?
      WHERE NOT EXISTS (
        SELECT 1 FROM utilisateur WHERE LOWER(email) = ?
      )
      ''',
      [
        DonneesReference.nomAdministrateur,
        DonneesReference.prenomAdministrateur,
        email,
        motDePasseHashe,
        RoleUtilisateur.administrateur.valeur,
        DateTime.now().toIso8601String(),
        email,
      ],
    );
  }

  static Future<void> _migrerVersVersion(Database db, int version) async {
    switch (version) {
      case 1:
        await _creerTablesVersion1(db);
        await insererDonneesReferencesSiAbsentes(db);
      case 2:
        await _ajouterPhotoProfilUtilisateur(db);
      case 3:
        await _ajouterDemandesOrganisateur(db);
        await _ajouterMotifRefusFestival(db);
        await _creerTableNotification(db);
    }
  }

  static Future<void> _ajouterDemandesOrganisateur(Database db) async {
    await db.execute(
      'ALTER TABLE utilisateur ADD COLUMN role_demande TEXT',
    );
    await db.execute(
      'ALTER TABLE utilisateur ADD COLUMN statut_demande_organisateur TEXT',
    );
  }

  static Future<void> _ajouterMotifRefusFestival(Database db) async {
    await db.execute(
      'ALTER TABLE festival ADD COLUMN motif_refus TEXT',
    );
  }

  static Future<void> _creerTableNotification(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS notification (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        id_utilisateur INTEGER NOT NULL,
        type TEXT NOT NULL,
        titre TEXT NOT NULL,
        message TEXT NOT NULL,
        lu INTEGER NOT NULL DEFAULT 0,
        date_creation TEXT NOT NULL,
        id_reference INTEGER,
        FOREIGN KEY (id_utilisateur) REFERENCES utilisateur (id)
      )
    ''');
  }

  static Future<void> _ajouterPhotoProfilUtilisateur(Database db) async {
    await db.execute(
      'ALTER TABLE utilisateur ADD COLUMN photo_profil TEXT',
    );
  }

  static Future<void> _creerTablesVersion1(Database db) async {
    await _creerTableUtilisateur(db);
    await _creerTableRegion(db);
    await _creerTableCategorie(db);
    await _creerTableFestival(db);
    await _creerTableProgramme(db);
    await _creerTableFavori(db);
    await _creerTableNotification(db);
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
        date_creation TEXT NOT NULL,
        photo_profil TEXT,
        role_demande TEXT,
        statut_demande_organisateur TEXT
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
        motif_refus TEXT,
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
