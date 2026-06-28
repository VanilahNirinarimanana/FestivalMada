import 'package:festivalmada/shared/models/utilisateur.dart';
import 'package:festivalmada/shared/utils/enumerations.dart';

class Autorisation {
  Autorisation._();

  static void verifierConnecte(Utilisateur? utilisateur) {
    if (utilisateur?.id == null) {
      throw ArgumentError('Vous devez être connecté pour effectuer cette action.');
    }
  }

  static void verifierAdministrateur(Utilisateur? utilisateur) {
    verifierConnecte(utilisateur);
    if (utilisateur!.role != RoleUtilisateur.administrateur) {
      throw ArgumentError(
        'Accès réservé aux administrateurs.',
      );
    }
  }

  static void verifierOrganisateurOuAdministrateur(Utilisateur? utilisateur) {
    verifierConnecte(utilisateur);
    if (utilisateur!.role != RoleUtilisateur.organisateur &&
        utilisateur.role != RoleUtilisateur.administrateur) {
      throw ArgumentError(
        'Accès réservé aux organisateurs et administrateurs.',
      );
    }
  }

  static void verifierProprietaire({
    required int idUtilisateurCourant,
    required int idUtilisateurCible,
    Utilisateur? utilisateurCourant,
  }) {
    verifierConnecte(utilisateurCourant);
    if (utilisateurCourant!.role == RoleUtilisateur.administrateur) {
      return;
    }
    if (idUtilisateurCourant != idUtilisateurCible) {
      throw ArgumentError(
        'Vous ne pouvez effectuer cette action que sur votre propre compte.',
      );
    }
  }

  static bool estAdministrateur(Utilisateur? utilisateur) {
    return utilisateur?.role == RoleUtilisateur.administrateur;
  }

  static bool estOrganisateurOuAdministrateur(Utilisateur? utilisateur) {
    final role = utilisateur?.role;
    return role == RoleUtilisateur.organisateur ||
        role == RoleUtilisateur.administrateur;
  }
}
