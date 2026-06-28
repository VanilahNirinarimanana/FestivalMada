import 'package:festivalmada/features/authentification/repositories/depot_utilisateur.dart';
import 'package:festivalmada/features/festivals/repositories/depot_festival.dart';
import 'package:festivalmada/features/notifications/services/service_notification.dart';
import 'package:festivalmada/features/programmes/repositories/depot_programme.dart';
import 'package:festivalmada/shared/models/programme.dart';
import 'package:festivalmada/shared/utils/enumerations.dart';
import 'package:festivalmada/shared/utils/gestion_erreurs.dart';
import 'package:festivalmada/shared/utils/validation_champs.dart';

class ServiceProgramme {
  ServiceProgramme({
    DepotProgramme? depotProgramme,
    DepotFestival? depotFestival,
    DepotUtilisateur? depotUtilisateur,
    ServiceNotification? serviceNotification,
  })  : _depotProgramme = depotProgramme ?? DepotProgramme(),
        _depotFestival = depotFestival ?? DepotFestival(),
        _depotUtilisateur = depotUtilisateur ?? DepotUtilisateur(),
        _serviceNotification = serviceNotification ?? ServiceNotification();

  final DepotProgramme _depotProgramme;
  final DepotFestival _depotFestival;
  final DepotUtilisateur _depotUtilisateur;
  final ServiceNotification _serviceNotification;

  Future<Programme> ajouter(
    Programme programme,
    int idUtilisateurCourant,
  ) {
    return GestionErreurs.executer(() async {
      final programmeNormalise = _normaliser(programme);
      _verifierChampsObligatoires(programmeNormalise);
      _verifierHoraires(programmeNormalise);
      await _verifierFestivalExistant(programmeNormalise.idFestival);
      await _verifierDroitSurFestival(
        idFestival: programmeNormalise.idFestival,
        idUtilisateurCourant: idUtilisateurCourant,
      );
      await _verifierChevauchement(programmeNormalise);
      final programmeCree = await _depotProgramme.ajouter(programmeNormalise);
      await _notifierProgramme(
        programme: programmeCree,
        idFestival: programmeNormalise.idFestival,
        estModification: false,
      );
      return programmeCree;
    });
  }

  Future<Programme> modifier(
    Programme programme,
    int idUtilisateurCourant,
  ) {
    return GestionErreurs.executer(() async {
      final programmeNormalise = _normaliser(programme);
      _verifierIdentifiant(programmeNormalise.id);
      _verifierChampsObligatoires(programmeNormalise);
      _verifierHoraires(programmeNormalise);

      final programmeExistant =
          await _depotProgramme.obtenirParId(programmeNormalise.id!);
      if (programmeExistant == null) {
        throw ArgumentError('Programme introuvable.');
      }

      await _verifierFestivalExistant(programmeNormalise.idFestival);
      await _verifierDroitSurFestival(
        idFestival: programmeExistant.idFestival,
        idUtilisateurCourant: idUtilisateurCourant,
      );
      await _verifierChevauchement(
        programmeNormalise,
        idExclure: programmeNormalise.id,
      );

      final resultat = await _depotProgramme.modifier(programmeNormalise);
      await _notifierProgramme(
        programme: resultat,
        idFestival: programmeExistant.idFestival,
        estModification: true,
      );
      return resultat;
    });
  }

  Future<void> supprimer(int id, int idUtilisateurCourant) {
    return GestionErreurs.executer(() async {
      final programme = await _depotProgramme.obtenirParId(id);
      if (programme == null) {
        throw ArgumentError('Programme introuvable.');
      }

      await _verifierDroitSurFestival(
        idFestival: programme.idFestival,
        idUtilisateurCourant: idUtilisateurCourant,
      );

      final festival = await _depotFestival.obtenirParId(programme.idFestival);
      await _depotProgramme.supprimer(id);
      if (festival != null) {
        await _serviceNotification.notifierProgrammeSupprime(
          idOrganisateur: festival.idOrganisateur,
          titreProgramme: programme.titre,
          nomFestival: festival.nom,
        );
      }
    });
  }

  Future<Programme?> obtenirParId(int id) {
    return GestionErreurs.executer(() => _depotProgramme.obtenirParId(id));
  }

  Future<List<Programme>> obtenirTous() {
    return GestionErreurs.executer(() => _depotProgramme.obtenirTous());
  }

  Future<List<Programme>> obtenirParFestival(int idFestival) {
    return GestionErreurs.executer(
      () => _depotProgramme.obtenirParFestival(idFestival),
    );
  }

  Programme _normaliser(Programme programme) {
    return programme.copyWith(
      titre: ValidationChamps.normaliserTexte(programme.titre),
      description: programme.description?.trim().isEmpty == true
          ? null
          : programme.description?.trim(),
    );
  }

  void _verifierChampsObligatoires(Programme programme) {
    ValidationChamps.verifierTexteObligatoire(
      programme.titre,
      'Le titre du programme',
    );
  }

  void _verifierIdentifiant(int? id) {
    if (id == null) {
      throw ArgumentError('L\'identifiant du programme est obligatoire.');
    }
  }

  void _verifierHoraires(Programme programme) {
    if (programme.heureFin.isBefore(programme.heureDebut)) {
      throw ArgumentError(
        'L\'heure de fin ne peut pas être antérieure à l\'heure de début.',
      );
    }
  }

  Future<void> _verifierFestivalExistant(int idFestival) async {
    final festival = await _depotFestival.obtenirParId(idFestival);
    if (festival == null) {
      throw ArgumentError('Le festival associé est introuvable.');
    }
  }

  Future<void> _verifierDroitSurFestival({
    required int idFestival,
    required int idUtilisateurCourant,
  }) async {
    final festival = await _depotFestival.obtenirParId(idFestival);
    if (festival == null) {
      throw ArgumentError('Festival introuvable.');
    }

    final utilisateurCourant =
        await _depotUtilisateur.obtenirParId(idUtilisateurCourant);
    if (utilisateurCourant == null) {
      throw ArgumentError('Utilisateur introuvable.');
    }

    if (utilisateurCourant.role == RoleUtilisateur.administrateur) {
      return;
    }

    if (festival.idOrganisateur != idUtilisateurCourant) {
      throw ArgumentError(
        'Seul l\'organisateur du festival peut gérer son programme.',
      );
    }
  }

  Future<void> _verifierChevauchement(
    Programme programme, {
    int? idExclure,
  }) async {
    final programmes =
        await _depotProgramme.obtenirParFestival(programme.idFestival);

    for (final existant in programmes) {
      if (idExclure != null && existant.id == idExclure) {
        continue;
      }
      if (_seChevauchent(
        programme.heureDebut,
        programme.heureFin,
        existant.heureDebut,
        existant.heureFin,
      )) {
        throw ArgumentError(
          'Ce créneau chevauche « ${existant.titre} » '
          '(${_formaterPlageHoraire(existant.heureDebut, existant.heureFin)}).',
        );
      }
    }
  }

  bool _seChevauchent(
    DateTime debut1,
    DateTime fin1,
    DateTime debut2,
    DateTime fin2,
  ) {
    return debut1.isBefore(fin2) && fin1.isAfter(debut2);
  }

  String _formaterPlageHoraire(DateTime debut, DateTime fin) {
    return '${_formaterHeure(debut)} – ${_formaterHeure(fin)}';
  }

  String _formaterHeure(DateTime date) {
    return '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _notifierProgramme({
    required Programme programme,
    required int idFestival,
    required bool estModification,
  }) async {
    final festival = await _depotFestival.obtenirParId(idFestival);
    if (festival == null || programme.id == null) {
      return;
    }

    if (estModification) {
      await _serviceNotification.notifierProgrammeModifie(
        idOrganisateur: festival.idOrganisateur,
        titreProgramme: programme.titre,
        nomFestival: festival.nom,
        idProgramme: programme.id!,
      );
      return;
    }

    await _serviceNotification.notifierProgrammeAjoute(
      idOrganisateur: festival.idOrganisateur,
      titreProgramme: programme.titre,
      nomFestival: festival.nom,
      idProgramme: programme.id!,
    );
  }
}
