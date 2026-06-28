import 'package:festivalmada/features/authentification/repositories/depot_authentification.dart';
import 'package:festivalmada/features/authentification/services/service_authentification.dart';
import 'package:festivalmada/features/authentification/services/service_session.dart';
import 'package:festivalmada/shared/models/utilisateur.dart';
import 'package:festivalmada/shared/utils/enumerations.dart';

class ControleurAuthentification {
  ControleurAuthentification({
    ServiceAuthentification? serviceAuthentification,
    ServiceSession? serviceSession,
    DepotAuthentification? depotAuthentification,
  })  : _serviceAuthentification =
            serviceAuthentification ?? ServiceAuthentification(),
        _serviceSession = serviceSession ?? ServiceSession(),
        _depotAuthentification =
            depotAuthentification ?? DepotAuthentification();

  final ServiceAuthentification _serviceAuthentification;
  final ServiceSession _serviceSession;
  final DepotAuthentification _depotAuthentification;

  Future<Utilisateur> connexion({
    required String email,
    required String motDePasse,
  }) async {
    final utilisateur = await _serviceAuthentification.connexion(
      email: email,
      motDePasse: motDePasse,
    );
    await _serviceSession.sauvegarderSession(utilisateur.id!);
    return utilisateur;
  }

  Future<Utilisateur> inscription({
    required String nom,
    required String prenom,
    required String email,
    required String motDePasse,
    required String confirmationMotDePasse,
    required RoleUtilisateur role,
  }) async {
    final utilisateur = await _serviceAuthentification.inscription(
      nom: nom,
      prenom: prenom,
      email: email,
      motDePasse: motDePasse,
      confirmationMotDePasse: confirmationMotDePasse,
      role: role,
    );
    await _serviceSession.sauvegarderSession(utilisateur.id!);
    return utilisateur;
  }

  Future<void> deconnexion() async {
    await _serviceSession.effacerSession();
  }

  Future<Utilisateur?> utilisateurConnecte() async {
    final utilisateurId = await _serviceSession.obtenirUtilisateurId();
    if (utilisateurId == null) {
      return null;
    }

    final utilisateur = await _depotAuthentification.obtenirParId(utilisateurId);
    if (utilisateur == null) {
      await _serviceSession.effacerSession();
    }
    return utilisateur;
  }
}
