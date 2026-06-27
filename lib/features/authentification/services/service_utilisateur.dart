import 'package:festivalmada/shared/models/utilisateur.dart';
import 'package:festivalmada/features/authentification/repositories/depot_utilisateur.dart';

class ServiceUtilisateur {
  ServiceUtilisateur({DepotUtilisateur? depotUtilisateur})
      : _depotUtilisateur = depotUtilisateur ?? DepotUtilisateur();

  final DepotUtilisateur _depotUtilisateur;

  Future<Utilisateur> ajouter(Utilisateur utilisateur) async {
    _verifierChampsObligatoires(utilisateur);
    await _verifierEmailUnique(utilisateur.email);
    return _depotUtilisateur.ajouter(utilisateur);
  }

  Future<Utilisateur> modifier(Utilisateur utilisateur) async {
    _verifierIdentifiant(utilisateur.id);
    _verifierChampsObligatoires(utilisateur);
    await _verifierEmailUnique(utilisateur.email, idExclu: utilisateur.id);
    return _depotUtilisateur.modifier(utilisateur);
  }

  Future<void> supprimer(int id) async {
    final utilisateur = await _depotUtilisateur.obtenirParId(id);
    if (utilisateur == null) {
      throw ArgumentError('Utilisateur introuvable.');
    }
    await _depotUtilisateur.supprimer(id);
  }

  Future<Utilisateur?> obtenirParId(int id) {
    return _depotUtilisateur.obtenirParId(id);
  }

  Future<List<Utilisateur>> obtenirTous() {
    return _depotUtilisateur.obtenirTous();
  }

  void _verifierChampsObligatoires(Utilisateur utilisateur) {
    if (utilisateur.nom.trim().isEmpty) {
      throw ArgumentError('Le nom est obligatoire.');
    }
    if (utilisateur.prenom.trim().isEmpty) {
      throw ArgumentError('Le prénom est obligatoire.');
    }
    if (utilisateur.email.trim().isEmpty) {
      throw ArgumentError('L\'email est obligatoire.');
    }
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
