import 'package:festivalmada/features/authentification/repositories/depot_utilisateur.dart';
import 'package:festivalmada/features/festivals/repositories/depot_categorie.dart';
import 'package:festivalmada/features/festivals/repositories/depot_festival.dart';
import 'package:festivalmada/shared/database/service_donnees_reference.dart';
import 'package:festivalmada/shared/models/categorie.dart';
import 'package:festivalmada/shared/utils/autorisation.dart';
import 'package:festivalmada/shared/utils/gestion_erreurs.dart';
import 'package:festivalmada/shared/utils/validation_champs.dart';

class ServiceCategorie {
  ServiceCategorie({
    DepotCategorie? depotCategorie,
    DepotFestival? depotFestival,
    DepotUtilisateur? depotUtilisateur,
  })  : _depotCategorie = depotCategorie ?? DepotCategorie(),
        _depotFestival = depotFestival ?? DepotFestival(),
        _depotUtilisateur = depotUtilisateur ?? DepotUtilisateur();

  final DepotCategorie _depotCategorie;
  final DepotFestival _depotFestival;
  final DepotUtilisateur _depotUtilisateur;

  Future<Categorie> ajouter(
    Categorie categorie,
    int idUtilisateurCourant,
  ) {
    return GestionErreurs.executer(() async {
      await _verifierAdministrateur(idUtilisateurCourant);
      final categorieNormalisee = _normaliser(categorie);
      _verifierNom(categorieNormalisee.nom);
      return _depotCategorie.ajouter(categorieNormalisee);
    });
  }

  Future<Categorie> modifier(
    Categorie categorie,
    int idUtilisateurCourant,
  ) {
    return GestionErreurs.executer(() async {
      await _verifierAdministrateur(idUtilisateurCourant);
      _verifierIdentifiant(categorie.id);
      final categorieNormalisee = _normaliser(categorie);
      _verifierNom(categorieNormalisee.nom);
      return _depotCategorie.modifier(categorieNormalisee);
    });
  }

  Future<void> supprimer(int id, int idUtilisateurCourant) {
    return GestionErreurs.executer(() async {
      await _verifierAdministrateur(idUtilisateurCourant);
      final categorie = await _depotCategorie.obtenirParId(id);
      if (categorie == null) {
        throw ArgumentError('Catégorie introuvable.');
      }
      await _verifierCategorieNonUtilisee(id);
      await _depotCategorie.supprimer(id);
    });
  }

  Future<Categorie?> obtenirParId(int id) {
    return GestionErreurs.executer(() => _depotCategorie.obtenirParId(id));
  }

  Future<List<Categorie>> obtenirTous() {
    return GestionErreurs.executer(() async {
      await ServiceDonneesReference.garantirDonneesPresentes();
      return _depotCategorie.obtenirTous();
    });
  }

  Categorie _normaliser(Categorie categorie) {
    return categorie.copyWith(
      nom: ValidationChamps.normaliserTexte(categorie.nom),
      description: categorie.description?.trim().isEmpty == true
          ? null
          : categorie.description?.trim(),
    );
  }

  Future<void> _verifierAdministrateur(int idUtilisateurCourant) async {
    final utilisateur =
        await _depotUtilisateur.obtenirParId(idUtilisateurCourant);
    Autorisation.verifierAdministrateur(utilisateur);
  }

  void _verifierNom(String nom) {
    ValidationChamps.verifierTexteObligatoire(nom, 'Le nom de la catégorie');
  }

  void _verifierIdentifiant(int? id) {
    if (id == null) {
      throw ArgumentError('L\'identifiant de la catégorie est obligatoire.');
    }
  }

  Future<void> _verifierCategorieNonUtilisee(int idCategorie) async {
    final festivals = await _depotFestival.obtenirTous();
    final categorieUtilisee = festivals.any(
      (festival) => festival.idCategorie == idCategorie,
    );
    if (categorieUtilisee) {
      throw ArgumentError(
        'Impossible de supprimer une catégorie associée à un festival.',
      );
    }
  }
}
