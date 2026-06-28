import 'package:festivalmada/shared/models/utilisateur.dart';
import 'package:festivalmada/features/authentification/services/service_utilisateur.dart';

class ControleurUtilisateur {
  ControleurUtilisateur({ServiceUtilisateur? serviceUtilisateur})
      : _serviceUtilisateur = serviceUtilisateur ?? ServiceUtilisateur();

  final ServiceUtilisateur _serviceUtilisateur;

  Future<Utilisateur> ajouter(Utilisateur utilisateur) {
    return _serviceUtilisateur.ajouter(utilisateur);
  }

  Future<Utilisateur> modifier(
    Utilisateur utilisateur,
    int idUtilisateurCourant,
  ) {
    return _serviceUtilisateur.modifier(utilisateur, idUtilisateurCourant);
  }

  Future<void> supprimer(int id, int idUtilisateurCourant) {
    return _serviceUtilisateur.supprimer(id, idUtilisateurCourant);
  }

  Future<Utilisateur?> obtenirParId(int id) {
    return _serviceUtilisateur.obtenirParId(id);
  }

  Future<List<Utilisateur>> obtenirTous(int idUtilisateurCourant) {
    return _serviceUtilisateur.obtenirTous(idUtilisateurCourant);
  }

  Future<Map<int, String>> obtenirNomsParIds(Set<int> ids) {
    return _serviceUtilisateur.obtenirNomsParIds(ids);
  }
}
