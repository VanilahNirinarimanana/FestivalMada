import 'package:festivalmada/shared/utils/enumerations.dart';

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

  static String formaterDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  static String initiales(String prenom, String nom) {
    final premiereInitiale =
        prenom.trim().isNotEmpty ? prenom.trim()[0].toUpperCase() : '';
    final secondeInitiale =
        nom.trim().isNotEmpty ? nom.trim()[0].toUpperCase() : '';
    return '$premiereInitiale$secondeInitiale';
  }
}
