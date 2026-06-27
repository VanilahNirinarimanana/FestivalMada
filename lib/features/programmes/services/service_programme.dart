import 'package:festivalmada/shared/models/programme.dart';
import 'package:festivalmada/features/festivals/repositories/depot_festival.dart';
import 'package:festivalmada/features/programmes/repositories/depot_programme.dart';
import 'package:festivalmada/features/authentification/repositories/depot_utilisateur.dart';
import 'package:festivalmada/shared/utils/enumerations.dart';

class ServiceProgramme {
  ServiceProgramme({
    DepotProgramme? depotProgramme,
    DepotFestival? depotFestival,
    DepotUtilisateur? depotUtilisateur,
  })  : _depotProgramme = depotProgramme ?? DepotProgramme(),
        _depotFestival = depotFestival ?? DepotFestival(),
        _depotUtilisateur = depotUtilisateur ?? DepotUtilisateur();

  final DepotProgramme _depotProgramme;
  final DepotFestival _depotFestival;
  final DepotUtilisateur _depotUtilisateur;

  Future<Programme> ajouter(
    Programme programme,
    int idUtilisateurCourant,
  ) async {
    _verifierChampsObligatoires(programme);
    _verifierHoraires(programme);
    await _verifierFestivalExistant(programme.idFestival);
    await _verifierDroitSurFestival(
      idFestival: programme.idFestival,
      idUtilisateurCourant: idUtilisateurCourant,
    );
    return _depotProgramme.ajouter(programme);
  }

  Future<Programme> modifier(
    Programme programme,
    int idUtilisateurCourant,
  ) async {
    _verifierIdentifiant(programme.id);
    _verifierChampsObligatoires(programme);
    _verifierHoraires(programme);

    final programmeExistant =
        await _depotProgramme.obtenirParId(programme.id!);
    if (programmeExistant == null) {
      throw ArgumentError('Programme introuvable.');
    }

    await _verifierFestivalExistant(programme.idFestival);
    await _verifierDroitSurFestival(
      idFestival: programmeExistant.idFestival,
      idUtilisateurCourant: idUtilisateurCourant,
    );

    return _depotProgramme.modifier(programme);
  }

  Future<void> supprimer(int id, int idUtilisateurCourant) async {
    final programme = await _depotProgramme.obtenirParId(id);
    if (programme == null) {
      throw ArgumentError('Programme introuvable.');
    }

    await _verifierDroitSurFestival(
      idFestival: programme.idFestival,
      idUtilisateurCourant: idUtilisateurCourant,
    );

    await _depotProgramme.supprimer(id);
  }

  Future<Programme?> obtenirParId(int id) {
    return _depotProgramme.obtenirParId(id);
  }

  Future<List<Programme>> obtenirTous() {
    return _depotProgramme.obtenirTous();
  }

  void _verifierChampsObligatoires(Programme programme) {
    if (programme.titre.trim().isEmpty) {
      throw ArgumentError('Le titre du programme est obligatoire.');
    }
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
}
