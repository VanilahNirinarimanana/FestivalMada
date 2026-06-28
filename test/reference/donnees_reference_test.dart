import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:festivalmada/features/authentification/repositories/depot_utilisateur.dart';
import 'package:festivalmada/features/authentification/services/etat_authentification.dart';
import 'package:festivalmada/features/festivals/controllers/controleur_categorie.dart';
import 'package:festivalmada/features/festivals/controllers/controleur_festival.dart';
import 'package:festivalmada/features/festivals/controllers/controleur_region.dart';
import 'package:festivalmada/shared/database/donnees_reference.dart';
import 'package:festivalmada/shared/database/migrations.dart';
import 'package:festivalmada/shared/database/service_base_donnees.dart';
import 'package:festivalmada/shared/models/festival.dart';
import 'package:festivalmada/shared/utils/enumerations.dart';

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    // Utilise une base en mémoire isolée pour chaque test afin d'éviter
    // tout conflit de fichier avec les autres suites exécutées en parallèle.
    await ServiceBaseDonnees.instance.fermer();
    await ServiceBaseDonnees.instance.initialiser(
      cheminPersonnalise: inMemoryDatabasePath,
    );
  });

  tearDown(() async {
    await ServiceBaseDonnees.instance.fermer();
  });

  group('Données de référence — régions', () {
    test('Une installation fraîche contient les 23 régions officielles',
        () async {
      final regions = await ControleurRegion().obtenirTous();

      expect(
        regions.length,
        DonneesReference.regions.length,
        reason:
            'Le nombre de régions doit correspondre aux 23 régions officielles.',
      );
    });

    test('Chaque région définie est présente en base', () async {
      final regions = await ControleurRegion().obtenirTous();
      final nomsEnBase = regions.map((r) => r.nom).toSet();

      for (final regionRef in DonneesReference.regions) {
        expect(
          nomsEnBase,
          contains(regionRef['nom']),
          reason: 'La région "${regionRef['nom']}" doit être présente.',
        );
      }
    });

    test('Appels multiples à insererDonneesReferencesSiAbsentes sans doublon',
        () async {
      await Migrations.insererDonneesReferencesSiAbsentes(
        ServiceBaseDonnees.instance.baseDonnees,
      );
      await Migrations.insererDonneesReferencesSiAbsentes(
        ServiceBaseDonnees.instance.baseDonnees,
      );

      final regions = await ControleurRegion().obtenirTous();
      expect(regions.length, DonneesReference.regions.length);
    });
  });

  group('Données de référence — catégories', () {
    test('Une installation fraîche contient les 12 catégories par défaut',
        () async {
      final categories = await ControleurCategorie().obtenirTous();

      expect(
        categories.length,
        DonneesReference.categories.length,
        reason:
            'Le nombre de catégories doit correspondre aux catégories par défaut.',
      );
    });

    test('Chaque catégorie définie est présente en base', () async {
      final categories = await ControleurCategorie().obtenirTous();
      final nomsEnBase = categories.map((c) => c.nom).toSet();

      for (final categorieRef in DonneesReference.categories) {
        expect(
          nomsEnBase,
          contains(categorieRef['nom']),
          reason: 'La catégorie "${categorieRef['nom']}" doit être présente.',
        );
      }
    });

    test(
        'Appels multiples à insererDonneesReferencesSiAbsentes sans doublon',
        () async {
      await Migrations.insererDonneesReferencesSiAbsentes(
        ServiceBaseDonnees.instance.baseDonnees,
      );
      await Migrations.insererDonneesReferencesSiAbsentes(
        ServiceBaseDonnees.instance.baseDonnees,
      );

      final categories = await ControleurCategorie().obtenirTous();
      expect(categories.length, DonneesReference.categories.length);
    });
  });

  group('Création de festival immédiatement après installation', () {
    test('Un organisateur peut créer un festival sans intervention manuelle',
        () async {
      final etatAuth = EtatAuthentification();
      final regions = await ControleurRegion().obtenirTous();
      final categories = await ControleurCategorie().obtenirTous();

      expect(regions, isNotEmpty,
          reason: 'Des régions doivent exister pour créer un festival.');
      expect(categories, isNotEmpty,
          reason: 'Des catégories doivent exister pour créer un festival.');

      final utilisateurInscrit = await etatAuth.controleur.inscription(
        nom: 'Rakoto',
        prenom: 'Jean',
        email: 'rakoto@festival.mg',
        motDePasse: 'MotDePasse123',
        confirmationMotDePasse: 'MotDePasse123',
        role: RoleUtilisateur.visiteur,
      );
      expect(utilisateurInscrit.id, isNotNull);

      final organisateur = await DepotUtilisateur().modifier(
        utilisateurInscrit.copyWith(role: RoleUtilisateur.organisateur),
      );

      final festival = Festival(
        nom: 'Donia',
        description: 'Grand festival de musique du nord de Madagascar.',
        dateDebut: DateTime(2025, 6, 1),
        dateFin: DateTime(2025, 6, 5),
        lieu: 'Nosy Be',
        statut: StatutFestival.enAttente,
        idRegion: regions.first.id!,
        idCategorie: categories.first.id!,
        idOrganisateur: organisateur.id!,
        dateCreation: DateTime.now(),
      );

      final festivalCree = await ControleurFestival().ajouter(
        festival,
        organisateur.id!,
      );

      expect(festivalCree.id, isNotNull);
      expect(festivalCree.nom, 'Donia');
      expect(festivalCree.statut, StatutFestival.enAttente);
    });

    test(
        'Le catalogue organisateur inclut ses festivals en attente de validation',
        () async {
      final etatAuth = EtatAuthentification();
      final regions = await ControleurRegion().obtenirTous();
      final categories = await ControleurCategorie().obtenirTous();

      final utilisateurInscrit = await etatAuth.controleur.inscription(
        nom: 'Rabe',
        prenom: 'Paul',
        email: 'rabe@festival.mg',
        motDePasse: 'MotDePasse123',
        confirmationMotDePasse: 'MotDePasse123',
        role: RoleUtilisateur.visiteur,
      );

      final organisateur = await DepotUtilisateur().modifier(
        utilisateurInscrit.copyWith(role: RoleUtilisateur.organisateur),
      );

      await ControleurFestival().ajouter(
        Festival(
          nom: 'Zegny Zo',
          description: 'Festival en attente visible dans le catalogue.',
          dateDebut: DateTime(2025, 8, 1),
          dateFin: DateTime(2025, 8, 3),
          lieu: 'Antananarivo',
          statut: StatutFestival.enAttente,
          idRegion: regions.first.id!,
          idCategorie: categories.first.id!,
          idOrganisateur: organisateur.id!,
          dateCreation: DateTime.now(),
        ),
        organisateur.id!,
      );

      final catalogue = await ControleurFestival().obtenirFestivalsCatalogue(
        idUtilisateurCourant: organisateur.id,
      );

      expect(
        catalogue.any(
          (festival) =>
              festival.nom == 'Zegny Zo' &&
              festival.statut == StatutFestival.enAttente,
        ),
        isTrue,
        reason:
            'L\'organisateur doit voir ses festivals non validés dans le catalogue.',
      );
    });
  });
}
