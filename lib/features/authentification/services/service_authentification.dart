import 'package:festivalmada/features/authentification/repositories/depot_authentification.dart';
import 'package:festivalmada/features/authentification/services/securite_mot_de_passe.dart';
import 'package:festivalmada/features/notifications/services/service_notification.dart';
import 'package:festivalmada/shared/models/utilisateur.dart';
import 'package:festivalmada/shared/utils/enumerations.dart';
import 'package:festivalmada/shared/utils/gestion_erreurs.dart';
import 'package:festivalmada/shared/utils/validation_champs.dart';

class ServiceAuthentification {
  ServiceAuthentification({
    DepotAuthentification? depotAuthentification,
    ServiceNotification? serviceNotification,
  })  : _depotAuthentification =
            depotAuthentification ?? DepotAuthentification(),
        _serviceNotification = serviceNotification ?? ServiceNotification();

  final DepotAuthentification _depotAuthentification;
  final ServiceNotification _serviceNotification;

  Future<Utilisateur> inscription({
    required String nom,
    required String prenom,
    required String email,
    required String motDePasse,
    required String confirmationMotDePasse,
    required RoleUtilisateur role,
  }) {
    return GestionErreurs.executer(() async {
      final emailNormalise = ValidationChamps.normaliserEmail(email);
      ValidationChamps.verifierTexteObligatoire(nom, 'Le nom');
      ValidationChamps.verifierTexteObligatoire(prenom, 'Le prénom');
      ValidationChamps.verifierEmail(emailNormalise);
      ValidationChamps.verifierMotDePasse(motDePasse);
      ValidationChamps.verifierConfirmationMotDePasse(
        motDePasse,
        confirmationMotDePasse,
      );
      _verifierRole(role);

      if (await _depotAuthentification.emailExiste(emailNormalise)) {
        throw ArgumentError('Cet email est déjà utilisé.');
      }

      final demandeOrganisateur = role == RoleUtilisateur.organisateur;

      final utilisateur = Utilisateur(
        nom: ValidationChamps.normaliserTexte(nom),
        prenom: ValidationChamps.normaliserTexte(prenom),
        email: emailNormalise,
        motDePasse: SecuriteMotDePasse.hasher(motDePasse),
        role: RoleUtilisateur.visiteur,
        dateCreation: DateTime.now(),
        roleDemande: demandeOrganisateur ? RoleUtilisateur.organisateur : null,
        statutDemandeOrganisateur: demandeOrganisateur
            ? StatutDemandeOrganisateur.enAttente
            : null,
      );

      final compte = await _depotAuthentification.creerCompte(utilisateur);

      if (demandeOrganisateur && compte.id != null) {
        await _serviceNotification.notifierDemandeOrganisateurSoumise(
          idUtilisateur: compte.id!,
          prenom: compte.prenom,
          nom: compte.nom,
        );
        await _serviceNotification.notifierAdministrateursDemandeOrganisateur(
          idDemandeur: compte.id!,
          prenom: compte.prenom,
          nom: compte.nom,
          email: compte.email,
        );
      }

      return compte;
    });
  }

  Future<Utilisateur> connexion({
    required String email,
    required String motDePasse,
  }) {
    return GestionErreurs.executer(() async {
      final emailNormalise = ValidationChamps.normaliserEmail(email);
      ValidationChamps.verifierEmail(emailNormalise);
      if (motDePasse.trim().isEmpty) {
        throw ArgumentError('Le mot de passe est obligatoire.');
      }

      return _depotAuthentification.connexion(
        emailNormalise,
        SecuriteMotDePasse.hasher(motDePasse),
      );
    });
  }

  void _verifierRole(RoleUtilisateur role) {
    if (role != RoleUtilisateur.visiteur &&
        role != RoleUtilisateur.organisateur) {
      throw ArgumentError('Ce rôle ne peut pas être sélectionné.');
    }
  }
}
