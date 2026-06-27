import 'package:festivalmada/features/profil/services/donnees_profil.dart';
import 'package:festivalmada/features/profil/services/service_profil.dart';
import 'package:festivalmada/shared/models/festival.dart';
import 'package:festivalmada/shared/models/utilisateur.dart';

class ControleurProfil {
  ControleurProfil({ServiceProfil? serviceProfil})
      : _serviceProfil = serviceProfil ?? ServiceProfil();

  final ServiceProfil _serviceProfil;

  Future<DonneesProfil> obtenirProfil(int idUtilisateur) {
    return _serviceProfil.obtenirProfil(idUtilisateur);
  }

  Future<Utilisateur> mettreAJourProfil({
    required int idUtilisateur,
    required String nom,
    required String prenom,
    required String email,
  }) {
    return _serviceProfil.mettreAJourProfil(
      idUtilisateur: idUtilisateur,
      nom: nom,
      prenom: prenom,
      email: email,
    );
  }

  Future<Utilisateur> mettreAJourPhotoProfil({
    required int idUtilisateur,
    required String? photoProfil,
  }) {
    return _serviceProfil.mettreAJourPhotoProfil(
      idUtilisateur: idUtilisateur,
      photoProfil: photoProfil,
    );
  }

  Future<Utilisateur> changerMotDePasse({
    required int idUtilisateur,
    required String motDePasseActuel,
    required String nouveauMotDePasse,
    required String confirmationMotDePasse,
  }) {
    return _serviceProfil.changerMotDePasse(
      idUtilisateur: idUtilisateur,
      motDePasseActuel: motDePasseActuel,
      nouveauMotDePasse: nouveauMotDePasse,
      confirmationMotDePasse: confirmationMotDePasse,
    );
  }

  Future<void> supprimerCompte({
    required int idUtilisateur,
    required String motDePasse,
  }) {
    return _serviceProfil.supprimerCompte(
      idUtilisateur: idUtilisateur,
      motDePasse: motDePasse,
    );
  }

  Future<List<Utilisateur>> listerUtilisateurs() {
    return _serviceProfil.listerUtilisateurs();
  }

  Future<List<Festival>> listerFestivalsEnAttente() {
    return _serviceProfil.listerFestivalsEnAttente();
  }

  Future<List<Festival>> listerFestivalsOrganisateur(int idOrganisateur) {
    return _serviceProfil.listerFestivalsOrganisateur(idOrganisateur);
  }

  Future<void> validerFestival(int idFestival) {
    return _serviceProfil.validerFestival(idFestival);
  }

  Future<void> refuserFestival(int idFestival) {
    return _serviceProfil.refuserFestival(idFestival);
  }
}
