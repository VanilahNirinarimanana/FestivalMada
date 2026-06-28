import 'package:festivalmada/features/profil/services/donnees_profil.dart';
import 'package:festivalmada/features/profil/services/service_profil.dart';
import 'package:festivalmada/shared/models/festival.dart';
import 'package:festivalmada/shared/models/utilisateur.dart';

class ControleurProfil {
  ControleurProfil({ServiceProfil? serviceProfil})
      : _serviceProfil = serviceProfil ?? ServiceProfil();

  final ServiceProfil _serviceProfil;

  Future<DonneesProfil> obtenirProfil({
    required int idUtilisateur,
    required int idUtilisateurCourant,
  }) {
    return _serviceProfil.obtenirProfil(
      idUtilisateur: idUtilisateur,
      idUtilisateurCourant: idUtilisateurCourant,
    );
  }

  Future<Utilisateur> mettreAJourProfil({
    required int idUtilisateur,
    required int idUtilisateurCourant,
    required String nom,
    required String prenom,
    required String email,
  }) {
    return _serviceProfil.mettreAJourProfil(
      idUtilisateur: idUtilisateur,
      idUtilisateurCourant: idUtilisateurCourant,
      nom: nom,
      prenom: prenom,
      email: email,
    );
  }

  Future<Utilisateur> mettreAJourPhotoProfil({
    required int idUtilisateur,
    required int idUtilisateurCourant,
    required String? photoProfil,
  }) {
    return _serviceProfil.mettreAJourPhotoProfil(
      idUtilisateur: idUtilisateur,
      idUtilisateurCourant: idUtilisateurCourant,
      photoProfil: photoProfil,
    );
  }

  Future<Utilisateur> changerMotDePasse({
    required int idUtilisateur,
    required int idUtilisateurCourant,
    required String motDePasseActuel,
    required String nouveauMotDePasse,
    required String confirmationMotDePasse,
  }) {
    return _serviceProfil.changerMotDePasse(
      idUtilisateur: idUtilisateur,
      idUtilisateurCourant: idUtilisateurCourant,
      motDePasseActuel: motDePasseActuel,
      nouveauMotDePasse: nouveauMotDePasse,
      confirmationMotDePasse: confirmationMotDePasse,
    );
  }

  Future<void> supprimerCompte({
    required int idUtilisateur,
    required int idUtilisateurCourant,
    required String motDePasse,
  }) {
    return _serviceProfil.supprimerCompte(
      idUtilisateur: idUtilisateur,
      idUtilisateurCourant: idUtilisateurCourant,
      motDePasse: motDePasse,
    );
  }

  Future<List<Utilisateur>> listerUtilisateurs({
    required int idUtilisateurCourant,
  }) {
    return _serviceProfil.listerUtilisateurs(
      idUtilisateurCourant: idUtilisateurCourant,
    );
  }

  Future<List<Festival>> listerFestivalsEnAttente({
    required int idUtilisateurCourant,
  }) {
    return _serviceProfil.listerFestivalsEnAttente(
      idUtilisateurCourant: idUtilisateurCourant,
    );
  }

  Future<List<Festival>> listerFestivalsOrganisateur({
    required int idOrganisateur,
    required int idUtilisateurCourant,
  }) {
    return _serviceProfil.listerFestivalsOrganisateur(
      idOrganisateur: idOrganisateur,
      idUtilisateurCourant: idUtilisateurCourant,
    );
  }

  Future<void> validerFestival({
    required int idFestival,
    required int idUtilisateurCourant,
  }) {
    return _serviceProfil.validerFestival(
      idFestival: idFestival,
      idUtilisateurCourant: idUtilisateurCourant,
    );
  }

  Future<void> refuserFestival({
    required int idFestival,
    required int idUtilisateurCourant,
    String? motifRefus,
  }) {
    return _serviceProfil.refuserFestival(
      idFestival: idFestival,
      idUtilisateurCourant: idUtilisateurCourant,
      motifRefus: motifRefus,
    );
  }

  Future<List<Utilisateur>> listerDemandesOrganisateur({
    required int idUtilisateurCourant,
  }) {
    return _serviceProfil.listerDemandesOrganisateur(
      idUtilisateurCourant: idUtilisateurCourant,
    );
  }

  Future<Utilisateur> approuverDemandeOrganisateur({
    required int idUtilisateur,
    required int idUtilisateurCourant,
  }) {
    return _serviceProfil.approuverDemandeOrganisateur(
      idUtilisateur: idUtilisateur,
      idUtilisateurCourant: idUtilisateurCourant,
    );
  }

  Future<Utilisateur> refuserDemandeOrganisateur({
    required int idUtilisateur,
    required int idUtilisateurCourant,
  }) {
    return _serviceProfil.refuserDemandeOrganisateur(
      idUtilisateur: idUtilisateur,
      idUtilisateurCourant: idUtilisateurCourant,
    );
  }
}
