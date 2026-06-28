import 'package:festivalmada/features/authentification/repositories/depot_utilisateur.dart';
import 'package:festivalmada/features/festivals/repositories/depot_festival.dart';
import 'package:festivalmada/features/festivals/repositories/depot_region.dart';
import 'package:festivalmada/shared/database/service_donnees_reference.dart';
import 'package:festivalmada/shared/models/region.dart';
import 'package:festivalmada/shared/utils/autorisation.dart';
import 'package:festivalmada/shared/utils/gestion_erreurs.dart';
import 'package:festivalmada/shared/utils/validation_champs.dart';

class ServiceRegion {
  ServiceRegion({
    DepotRegion? depotRegion,
    DepotFestival? depotFestival,
    DepotUtilisateur? depotUtilisateur,
  })  : _depotRegion = depotRegion ?? DepotRegion(),
        _depotFestival = depotFestival ?? DepotFestival(),
        _depotUtilisateur = depotUtilisateur ?? DepotUtilisateur();

  final DepotRegion _depotRegion;
  final DepotFestival _depotFestival;
  final DepotUtilisateur _depotUtilisateur;

  Future<Region> ajouter(
    Region region,
    int idUtilisateurCourant,
  ) {
    return GestionErreurs.executer(() async {
      await _verifierAdministrateur(idUtilisateurCourant);
      final regionNormalisee = _normaliser(region);
      _verifierNom(regionNormalisee.nom);
      return _depotRegion.ajouter(regionNormalisee);
    });
  }

  Future<Region> modifier(
    Region region,
    int idUtilisateurCourant,
  ) {
    return GestionErreurs.executer(() async {
      await _verifierAdministrateur(idUtilisateurCourant);
      _verifierIdentifiant(region.id);
      final regionNormalisee = _normaliser(region);
      _verifierNom(regionNormalisee.nom);
      return _depotRegion.modifier(regionNormalisee);
    });
  }

  Future<void> supprimer(int id, int idUtilisateurCourant) {
    return GestionErreurs.executer(() async {
      await _verifierAdministrateur(idUtilisateurCourant);
      final region = await _depotRegion.obtenirParId(id);
      if (region == null) {
        throw ArgumentError('Région introuvable.');
      }
      await _verifierRegionNonUtilisee(id);
      await _depotRegion.supprimer(id);
    });
  }

  Future<Region?> obtenirParId(int id) {
    return GestionErreurs.executer(() => _depotRegion.obtenirParId(id));
  }

  Future<List<Region>> obtenirTous() {
    return GestionErreurs.executer(() async {
      await ServiceDonneesReference.garantirDonneesPresentes();
      return _depotRegion.obtenirTous();
    });
  }

  Region _normaliser(Region region) {
    return region.copyWith(
      nom: ValidationChamps.normaliserTexte(region.nom),
      description: region.description?.trim().isEmpty == true
          ? null
          : region.description?.trim(),
    );
  }

  Future<void> _verifierAdministrateur(int idUtilisateurCourant) async {
    final utilisateur =
        await _depotUtilisateur.obtenirParId(idUtilisateurCourant);
    Autorisation.verifierAdministrateur(utilisateur);
  }

  void _verifierNom(String nom) {
    ValidationChamps.verifierTexteObligatoire(nom, 'Le nom de la région');
  }

  void _verifierIdentifiant(int? id) {
    if (id == null) {
      throw ArgumentError('L\'identifiant de la région est obligatoire.');
    }
  }

  Future<void> _verifierRegionNonUtilisee(int idRegion) async {
    final festivals = await _depotFestival.obtenirTous();
    final regionUtilisee = festivals.any(
      (festival) => festival.idRegion == idRegion,
    );
    if (regionUtilisee) {
      throw ArgumentError(
        'Impossible de supprimer une région associée à un festival.',
      );
    }
  }
}
