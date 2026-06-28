import 'package:festivalmada/features/authentification/repositories/depot_utilisateur.dart';
import 'package:festivalmada/features/festivals/repositories/depot_categorie.dart';
import 'package:festivalmada/features/festivals/repositories/depot_festival.dart';
import 'package:festivalmada/features/festivals/repositories/depot_region.dart';
import 'package:festivalmada/features/festivals/widgets/utilitaires_festival.dart';
import 'package:festivalmada/features/notifications/services/service_notification.dart';
import 'package:festivalmada/shared/models/festival.dart';
import 'package:festivalmada/shared/utils/enumerations.dart';
import 'package:festivalmada/shared/utils/gestion_erreurs.dart';
import 'package:festivalmada/shared/utils/validation_champs.dart';

class ServiceFestival {
  ServiceFestival({
    DepotFestival? depotFestival,
    DepotRegion? depotRegion,
    DepotCategorie? depotCategorie,
    DepotUtilisateur? depotUtilisateur,
    ServiceNotification? serviceNotification,
  })  : _depotFestival = depotFestival ?? DepotFestival(),
        _depotRegion = depotRegion ?? DepotRegion(),
        _depotCategorie = depotCategorie ?? DepotCategorie(),
        _depotUtilisateur = depotUtilisateur ?? DepotUtilisateur(),
        _serviceNotification = serviceNotification ?? ServiceNotification();

  final DepotFestival _depotFestival;
  final DepotRegion _depotRegion;
  final DepotCategorie _depotCategorie;
  final DepotUtilisateur _depotUtilisateur;
  final ServiceNotification _serviceNotification;

  Future<Festival> ajouter(
    Festival festival,
    int idUtilisateurCourant,
  ) {
    return GestionErreurs.executer(() async {
      final festivalNormalise = _normaliserFestival(festival);
      _verifierChampsObligatoires(festivalNormalise);
      _verifierDates(festivalNormalise);
      await _verifierReferences(festivalNormalise);
      await _verifierOrganisateur(festivalNormalise.idOrganisateur);
      await _verifierDroitOrganisateur(
        idOrganisateur: festivalNormalise.idOrganisateur,
        idUtilisateurCourant: idUtilisateurCourant,
      );
      await _verifierFestivalNonDuplique(
        nom: festivalNormalise.nom,
        idOrganisateur: festivalNormalise.idOrganisateur,
      );
      final festivalCree = await _depotFestival.ajouter(festivalNormalise);
      if (festivalCree.id != null) {
        await _serviceNotification.notifierFestivalSoumis(
          idOrganisateur: festivalCree.idOrganisateur,
          nomFestival: festivalCree.nom,
          idFestival: festivalCree.id!,
        );
        final organisateur =
            await _depotUtilisateur.obtenirParId(festivalCree.idOrganisateur);
        if (organisateur != null) {
          await _serviceNotification.notifierAdministrateursFestivalSoumis(
            nomFestival: festivalCree.nom,
            idFestival: festivalCree.id!,
            nomOrganisateur: '${organisateur.prenom} ${organisateur.nom}',
          );
        }
      }
      return festivalCree;
    });
  }

  Future<Festival> modifier(
    Festival festival,
    int idUtilisateurCourant,
  ) {
    return GestionErreurs.executer(() async {
      final festivalNormalise = _normaliserFestival(festival);
      _verifierIdentifiant(festivalNormalise.id);
      _verifierChampsObligatoires(festivalNormalise);
      _verifierDates(festivalNormalise);
      await _verifierReferences(festivalNormalise);

      final festivalExistant =
          await _depotFestival.obtenirParId(festivalNormalise.id!);
      if (festivalExistant == null) {
        throw ArgumentError('Festival introuvable.');
      }

      await _verifierDroitOrganisateur(
        idOrganisateur: festivalExistant.idOrganisateur,
        idUtilisateurCourant: idUtilisateurCourant,
      );
      await _verifierFestivalNonDuplique(
        nom: festivalNormalise.nom,
        idOrganisateur: festivalExistant.idOrganisateur,
        idExclu: festivalNormalise.id,
      );

      final festivalModifie = festivalNormalise.copyWith(
        idOrganisateur: festivalExistant.idOrganisateur,
        dateModification: DateTime.now(),
      );
      final resultat = await _depotFestival.modifier(festivalModifie);
      if (resultat.id != null) {
        await _serviceNotification.notifierFestivalModifie(
          idOrganisateur: resultat.idOrganisateur,
          nomFestival: resultat.nom,
          idFestival: resultat.id!,
        );
      }
      return resultat;
    });
  }

  Future<void> supprimer(int id, int idUtilisateurCourant) {
    return GestionErreurs.executer(() async {
      final festival = await _depotFestival.obtenirParId(id);
      if (festival == null) {
        throw ArgumentError('Festival introuvable.');
      }

      await _verifierDroitOrganisateur(
        idOrganisateur: festival.idOrganisateur,
        idUtilisateurCourant: idUtilisateurCourant,
      );

      final utilisateurCourant =
          await _depotUtilisateur.obtenirParId(idUtilisateurCourant);
      final parAdministrateur = utilisateurCourant?.role ==
          RoleUtilisateur.administrateur &&
          festival.idOrganisateur != idUtilisateurCourant;

      await _depotFestival.supprimer(id);
      await _serviceNotification.notifierFestivalSupprime(
        idOrganisateur: festival.idOrganisateur,
        nomFestival: festival.nom,
        parAdministrateur: parAdministrateur,
      );
    });
  }

  Future<Festival?> obtenirParId(int id) {
    return GestionErreurs.executer(() => _depotFestival.obtenirParId(id));
  }

  Future<List<Festival>> obtenirTous() {
    return GestionErreurs.executer(() => _depotFestival.obtenirTous());
  }

  Future<List<Festival>> rechercher({
    String? terme,
    int? idRegion,
    int? idCategorie,
  }) {
    return GestionErreurs.executer(
      () => _depotFestival.listerAvecFiltres(
        terme: terme,
        idRegion: idRegion,
        idCategorie: idCategorie,
        statut: StatutFestival.valide,
      ),
    );
  }

  Future<List<Festival>> obtenirFestivalsValides() {
    return rechercher();
  }

  Future<List<Festival>> obtenirFestivalsCatalogue({
    int? idUtilisateurCourant,
  }) {
    return GestionErreurs.executer(() async {
      int? idOrganisateurCatalogue;

      if (idUtilisateurCourant != null) {
        final utilisateur =
            await _depotUtilisateur.obtenirParId(idUtilisateurCourant);
        if (utilisateur != null &&
            (utilisateur.role == RoleUtilisateur.organisateur ||
                utilisateur.role == RoleUtilisateur.administrateur)) {
          idOrganisateurCatalogue = idUtilisateurCourant;
        }
      }

      return _depotFestival.listerCatalogue(
        idOrganisateur: idOrganisateurCatalogue,
      );
    });
  }

  Festival _normaliserFestival(Festival festival) {
    return festival.copyWith(
      nom: ValidationChamps.normaliserTexte(festival.nom),
      lieu: ValidationChamps.normaliserTexte(festival.lieu),
      description: festival.description?.trim().isEmpty == true
          ? null
          : festival.description?.trim(),
      image: festival.image?.trim().isEmpty == true
          ? null
          : festival.image?.trim(),
    );
  }

  void _verifierChampsObligatoires(Festival festival) {
    ValidationChamps.verifierTexteObligatoire(festival.nom, 'Le nom du festival');
    ValidationChamps.verifierTexteObligatoire(festival.lieu, 'Le lieu du festival');
  }

  void _verifierIdentifiant(int? id) {
    if (id == null) {
      throw ArgumentError('L\'identifiant du festival est obligatoire.');
    }
  }

  void _verifierDates(Festival festival) {
    if (festival.dateFin.isBefore(festival.dateDebut)) {
      throw ArgumentError(
        'La date de fin ne peut pas être antérieure à la date de début.',
      );
    }
  }

  Future<void> _verifierReferences(Festival festival) async {
    final region = await _depotRegion.obtenirParId(festival.idRegion);
    if (region == null) {
      throw ArgumentError('La région sélectionnée est introuvable.');
    }

    final categorie = await _depotCategorie.obtenirParId(festival.idCategorie);
    if (categorie == null) {
      throw ArgumentError('La catégorie sélectionnée est introuvable.');
    }
  }

  Future<void> _verifierOrganisateur(int idOrganisateur) async {
    final organisateur = await _depotUtilisateur.obtenirParId(idOrganisateur);
    if (organisateur == null) {
      throw ArgumentError('L\'organisateur est introuvable.');
    }
    if (organisateur.role != RoleUtilisateur.organisateur &&
        organisateur.role != RoleUtilisateur.administrateur) {
      throw ArgumentError(
        'Seul un organisateur ou un administrateur peut créer un festival.',
      );
    }
  }

  Future<void> _verifierDroitOrganisateur({
    required int idOrganisateur,
    required int idUtilisateurCourant,
  }) async {
    final utilisateurCourant =
        await _depotUtilisateur.obtenirParId(idUtilisateurCourant);
    if (utilisateurCourant == null) {
      throw ArgumentError('Utilisateur introuvable.');
    }

    if (utilisateurCourant.role == RoleUtilisateur.administrateur) {
      return;
    }

    if (idOrganisateur != idUtilisateurCourant) {
      throw ArgumentError(
        'Un organisateur ne peut modifier que ses propres festivals.',
      );
    }
  }

  Future<void> _verifierFestivalNonDuplique({
    required String nom,
    required int idOrganisateur,
    int? idExclu,
  }) async {
    final festivalExistant = await _depotFestival.obtenirParNomEtOrganisateur(
      nom: nom,
      idOrganisateur: idOrganisateur,
      idExclu: idExclu,
    );
    if (festivalExistant != null) {
      final libelleStatut =
          UtilitairesFestival.libelleStatut(festivalExistant.statut);
      throw ArgumentError(
        'Un festival nommé « ${festivalExistant.nom} » existe déjà '
        'dans votre compte (statut : $libelleStatut). '
        'Consultez le tableau de bord organisateur ou modifiez ce festival.',
      );
    }
  }
}
