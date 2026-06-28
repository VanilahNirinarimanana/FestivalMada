import 'package:festivalmada/features/authentification/repositories/depot_utilisateur.dart';
import 'package:festivalmada/shared/models/utilisateur.dart';
import 'package:festivalmada/shared/utils/autorisation.dart';
import 'package:festivalmada/shared/utils/gestion_erreurs.dart';
import 'package:festivalmada/shared/utils/validation_champs.dart';

class ServiceUtilisateur {
  ServiceUtilisateur({DepotUtilisateur? depotUtilisateur})
      : _depotUtilisateur = depotUtilisateur ?? DepotUtilisateur();

  final DepotUtilisateur _depotUtilisateur;

  Future<Utilisateur> ajouter(Utilisateur utilisateur) {
    return GestionErreurs.executer(() async {
      final utilisateurNormalise = _normaliser(utilisateur);
      _verifierChampsObligatoires(utilisateurNormalise);
      ValidationChamps.verifierEmail(utilisateurNormalise.email);
      await _verifierEmailUnique(utilisateurNormalise.email);
      return _depotUtilisateur.ajouter(utilisateurNormalise);
    });
  }

  Future<Utilisateur> modifier(
    Utilisateur utilisateur,
    int idUtilisateurCourant,
  ) {
    return GestionErreurs.executer(() async {
      await _verifierAdministrateur(idUtilisateurCourant);
      _verifierIdentifiant(utilisateur.id);
      final utilisateurNormalise = _normaliser(utilisateur);
      _verifierChampsObligatoires(utilisateurNormalise);
      ValidationChamps.verifierEmail(utilisateurNormalise.email);
      await _verifierEmailUnique(
        utilisateurNormalise.email,
        idExclu: utilisateur.id,
      );
      return _depotUtilisateur.modifier(utilisateurNormalise);
    });
  }

  Future<void> supprimer(int id, int idUtilisateurCourant) {
    return GestionErreurs.executer(() async {
      await _verifierAdministrateur(idUtilisateurCourant);
      final utilisateur = await _depotUtilisateur.obtenirParId(id);
      if (utilisateur == null) {
        throw ArgumentError('Utilisateur introuvable.');
      }
      await _depotUtilisateur.supprimer(id);
    });
  }

  Future<Utilisateur?> obtenirParId(int id) {
    return GestionErreurs.executer(() => _depotUtilisateur.obtenirParId(id));
  }

  Future<List<Utilisateur>> obtenirTous(int idUtilisateurCourant) {
    return GestionErreurs.executer(() async {
      await _verifierAdministrateur(idUtilisateurCourant);
      return _depotUtilisateur.obtenirTous();
    });
  }

  Future<Map<int, String>> obtenirNomsParIds(Set<int> ids) {
    return GestionErreurs.executer(
      () => _depotUtilisateur.obtenirNomsParIds(ids),
    );
  }

  Utilisateur _normaliser(Utilisateur utilisateur) {
    return utilisateur.copyWith(
      nom: ValidationChamps.normaliserTexte(utilisateur.nom),
      prenom: ValidationChamps.normaliserTexte(utilisateur.prenom),
      email: ValidationChamps.normaliserEmail(utilisateur.email),
    );
  }

  Future<void> _verifierAdministrateur(int idUtilisateurCourant) async {
    final utilisateur =
        await _depotUtilisateur.obtenirParId(idUtilisateurCourant);
    Autorisation.verifierAdministrateur(utilisateur);
  }

  void _verifierChampsObligatoires(Utilisateur utilisateur) {
    ValidationChamps.verifierTexteObligatoire(utilisateur.nom, 'Le nom');
    ValidationChamps.verifierTexteObligatoire(utilisateur.prenom, 'Le prénom');
    ValidationChamps.verifierTexteObligatoire(utilisateur.email, 'L\'email');
    if (utilisateur.motDePasse.trim().isEmpty) {
      throw ArgumentError('Le mot de passe est obligatoire.');
    }
  }

  void _verifierIdentifiant(int? id) {
    if (id == null) {
      throw ArgumentError('L\'identifiant de l\'utilisateur est obligatoire.');
    }
  }

  Future<void> _verifierEmailUnique(String email, {int? idExclu}) async {
    final utilisateurs = await _depotUtilisateur.obtenirTous();
    final emailExiste = utilisateurs.any(
      (utilisateur) =>
          utilisateur.email.toLowerCase() == email.toLowerCase() &&
          utilisateur.id != idExclu,
    );
    if (emailExiste) {
      throw ArgumentError('Cet email est déjà utilisé.');
    }
  }
}
