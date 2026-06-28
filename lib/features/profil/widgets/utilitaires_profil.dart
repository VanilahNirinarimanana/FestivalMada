import 'package:festivalmada/shared/utils/enumerations.dart';
import 'package:festivalmada/shared/utils/formatage_dates.dart';

class UtilitairesProfil {
  UtilitairesProfil._();

  static String libelleRole(RoleUtilisateur role) {
    switch (role) {
      case RoleUtilisateur.visiteur:
        return 'Visiteur';
      case RoleUtilisateur.organisateur:
        return 'Organisateur';
      case RoleUtilisateur.administrateur:
        return 'Administrateur';
    }
  }

  static String libelleStatutDemandeOrganisateur(
    StatutDemandeOrganisateur statut,
  ) {
    switch (statut) {
      case StatutDemandeOrganisateur.enAttente:
        return 'En attente';
      case StatutDemandeOrganisateur.accepte:
        return 'Accepté';
      case StatutDemandeOrganisateur.refuse:
        return 'Refusé';
    }
  }

  static String formaterDate(DateTime date) => FormatageDates.formaterDate(date);

  static String initiales(String prenom, String nom) {
    final premiereInitiale =
        prenom.trim().isNotEmpty ? prenom.trim()[0].toUpperCase() : '';
    final secondeInitiale =
        nom.trim().isNotEmpty ? nom.trim()[0].toUpperCase() : '';
    return '$premiereInitiale$secondeInitiale';
  }
}
