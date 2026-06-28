import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:festivalmada/features/authentification/repositories/depot_authentification.dart';
import 'package:festivalmada/features/authentification/services/etat_authentification.dart';
import 'package:festivalmada/features/notifications/controllers/controleur_notification.dart';
import 'package:festivalmada/features/profil/controllers/controleur_profil.dart';
import 'package:festivalmada/shared/database/donnees_reference.dart';
import 'package:festivalmada/shared/database/service_base_donnees.dart';
import 'package:festivalmada/shared/utils/enumerations.dart';

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await ServiceBaseDonnees.instance.fermer();
    await ServiceBaseDonnees.instance.initialiser(
      cheminPersonnalise: inMemoryDatabasePath,
    );
  });

  tearDown(() async {
    await ServiceBaseDonnees.instance.fermer();
  });

  group('Demande organisateur', () {
    test('Inscription organisateur crée un visiteur en attente', () async {
      final etatAuth = EtatAuthentification();

      final utilisateur = await etatAuth.controleur.inscription(
        nom: 'Rakoto',
        prenom: 'Jean',
        email: 'organisateur@test.mg',
        motDePasse: 'MotDePasse123',
        confirmationMotDePasse: 'MotDePasse123',
        role: RoleUtilisateur.organisateur,
      );

      expect(utilisateur.role, RoleUtilisateur.visiteur);
      expect(utilisateur.roleDemande, RoleUtilisateur.organisateur);
      expect(
        utilisateur.statutDemandeOrganisateur,
        StatutDemandeOrganisateur.enAttente,
      );
      expect(utilisateur.estOrganisateurEffectif, isFalse);
    });

    test('Approbation admin accorde les droits organisateur', () async {
      final etatAuth = EtatAuthentification();
      final controleurProfil = ControleurProfil();
      final controleurNotification = ControleurNotification();

      final inscrit = await etatAuth.controleur.inscription(
        nom: 'Rabe',
        prenom: 'Paul',
        email: 'org@test.mg',
        motDePasse: 'MotDePasse123',
        confirmationMotDePasse: 'MotDePasse123',
        role: RoleUtilisateur.organisateur,
      );

      final admin = await DepotAuthentification().obtenirParEmail(
        DonneesReference.emailAdministrateur,
      );
      expect(admin, isNotNull);

      final approuve = await controleurProfil.approuverDemandeOrganisateur(
        idUtilisateur: inscrit.id!,
        idUtilisateurCourant: admin!.id!,
      );

      expect(approuve.role, RoleUtilisateur.organisateur);
      expect(
        approuve.statutDemandeOrganisateur,
        StatutDemandeOrganisateur.accepte,
      );
      expect(approuve.estOrganisateurEffectif, isTrue);

      final notifications =
          await controleurNotification.obtenirParUtilisateur(inscrit.id!);
      expect(
        notifications.any(
          (notification) =>
              notification.type == TypeNotification.demandeOrganisateurApprouvee,
        ),
        isTrue,
      );
    });

    test('Refus admin conserve les droits visiteur', () async {
      final etatAuth = EtatAuthentification();
      final controleurProfil = ControleurProfil();
      final controleurNotification = ControleurNotification();

      final inscrit = await etatAuth.controleur.inscription(
        nom: 'Randria',
        prenom: 'Marie',
        email: 'refus@test.mg',
        motDePasse: 'MotDePasse123',
        confirmationMotDePasse: 'MotDePasse123',
        role: RoleUtilisateur.organisateur,
      );

      final admin = await DepotAuthentification().obtenirParEmail(
        DonneesReference.emailAdministrateur,
      );

      final refuse = await controleurProfil.refuserDemandeOrganisateur(
        idUtilisateur: inscrit.id!,
        idUtilisateurCourant: admin!.id!,
      );

      expect(refuse.role, RoleUtilisateur.visiteur);
      expect(refuse.roleDemande, isNull);
      expect(
        refuse.statutDemandeOrganisateur,
        StatutDemandeOrganisateur.refuse,
      );
      expect(refuse.estOrganisateurEffectif, isFalse);

      final notifications =
          await controleurNotification.obtenirParUtilisateur(inscrit.id!);
      expect(
        notifications.any(
          (notification) =>
              notification.type == TypeNotification.demandeOrganisateurRefusee,
        ),
        isTrue,
      );
    });
  });
}
