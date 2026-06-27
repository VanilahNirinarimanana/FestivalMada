import 'package:festivalmada/shared/models/utilisateur.dart';
import 'package:festivalmada/features/authentification/services/service_utilisateur.dart';

class ControleurUtilisateur {
  ControleurUtilisateur({ServiceUtilisateur? serviceUtilisateur})
      : _serviceUtilisateur = serviceUtilisateur ?? ServiceUtilisateur();

  final ServiceUtilisateur _serviceUtilisateur;

  Future<Utilisateur> ajouter(Utilisateur utilisateur) {
    return _serviceUtilisateur.ajouter(utilisateur);
  }

  Future<Utilisateur> modifier(Utilisateur utilisateur) {
    return _serviceUtilisateur.modifier(utilisateur);
  }

  Future<void> supprimer(int id) {
    return _serviceUtilisateur.supprimer(id);
  }

  Future<Utilisateur?> obtenirParId(int id) {
    return _serviceUtilisateur.obtenirParId(id);
  }

  Future<List<Utilisateur>> obtenirTous() {
    return _serviceUtilisateur.obtenirTous();
  }
}
