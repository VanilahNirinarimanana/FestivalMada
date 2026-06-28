import 'package:festivalmada/features/authentification/services/securite_mot_de_passe.dart';
import 'package:festivalmada/features/notifications/repositories/depot_notification.dart';
import 'package:festivalmada/features/notifications/services/service_notification.dart';
import 'package:festivalmada/features/profil/repositories/depot_profil.dart';
import 'package:festivalmada/features/profil/services/donnees_profil.dart';
import 'package:festivalmada/shared/models/festival.dart';
import 'package:festivalmada/shared/models/utilisateur.dart';
import 'package:festivalmada/shared/utils/autorisation.dart';
import 'package:festivalmada/shared/utils/enumerations.dart';
import 'package:festivalmada/shared/utils/gestion_erreurs.dart';
import 'package:festivalmada/shared/utils/validation_champs.dart';

class ServiceProfil {
  ServiceProfil({
    DepotProfil? depotProfil,
    ServiceNotification? serviceNotification,
    DepotNotification? depotNotification,
  })  : _depotProfil = depotProfil ?? DepotProfil(),
        _serviceNotification = serviceNotification ?? ServiceNotification(),
        _depotNotification = depotNotification ?? DepotNotification();

  final DepotProfil _depotProfil;
  final ServiceNotification _serviceNotification;
  final DepotNotification _depotNotification;

  Future<DonneesProfil> obtenirProfil({
    required int idUtilisateur,
    required int idUtilisateurCourant,
  }) {
    return GestionErreurs.executer(() async {
      await _verifierAccesProfil(
        idUtilisateur: idUtilisateur,
        idUtilisateurCourant: idUtilisateurCourant,
      );
      return _construireDonneesProfil(idUtilisateur);
    });
  }

  Future<Utilisateur> mettreAJourProfil({
    required int idUtilisateur,
    required int idUtilisateurCourant,
    required String nom,
    required String prenom,
    required String email,
  }) {
    return GestionErreurs.executer(() async {
      Autorisation.verifierProprietaire(
        idUtilisateurCourant: idUtilisateurCourant,
        idUtilisateurCible: idUtilisateur,
        utilisateurCourant:
            await _obtenirUtilisateurOuErreur(idUtilisateurCourant),
      );

      final utilisateur = await _obtenirUtilisateurOuErreur(idUtilisateur);
      final emailNormalise = ValidationChamps.normaliserEmail(email);

      ValidationChamps.verifierTexteObligatoire(nom, 'Le nom');
      ValidationChamps.verifierTexteObligatoire(prenom, 'Le prénom');
      ValidationChamps.verifierEmail(emailNormalise);
      await _verifierEmailUnique(emailNormalise, idExclu: idUtilisateur);

      final utilisateurModifie = utilisateur.copyWith(
        nom: ValidationChamps.normaliserTexte(nom),
        prenom: ValidationChamps.normaliserTexte(prenom),
        email: emailNormalise,
      );

      final resultat = await _depotProfil.modifier(utilisateurModifie);
      await _serviceNotification.notifierProfilModifie(
        idUtilisateur: idUtilisateur,
      );
      return resultat;
    });
  }

  Future<Utilisateur> mettreAJourPhotoProfil({
    required int idUtilisateur,
    required int idUtilisateurCourant,
    required String? photoProfil,
  }) {
    return GestionErreurs.executer(() async {
      Autorisation.verifierProprietaire(
        idUtilisateurCourant: idUtilisateurCourant,
        idUtilisateurCible: idUtilisateur,
        utilisateurCourant:
            await _obtenirUtilisateurOuErreur(idUtilisateurCourant),
      );

      final utilisateur = await _obtenirUtilisateurOuErreur(idUtilisateur);
      final photoNormalisee = photoProfil?.trim();

      final utilisateurModifie = utilisateur.copyWith(
        photoProfil: photoNormalisee?.isEmpty == true ? null : photoNormalisee,
      );

      return _depotProfil.modifier(utilisateurModifie);
    });
  }

  Future<Utilisateur> changerMotDePasse({
    required int idUtilisateur,
    required int idUtilisateurCourant,
    required String motDePasseActuel,
    required String nouveauMotDePasse,
    required String confirmationMotDePasse,
  }) {
    return GestionErreurs.executer(() async {
      Autorisation.verifierProprietaire(
        idUtilisateurCourant: idUtilisateurCourant,
        idUtilisateurCible: idUtilisateur,
        utilisateurCourant:
            await _obtenirUtilisateurOuErreur(idUtilisateurCourant),
      );

      final utilisateur = await _obtenirUtilisateurOuErreur(idUtilisateur);

      if (!SecuriteMotDePasse.verifier(
        motDePasseActuel,
        utilisateur.motDePasse,
      )) {
        throw ArgumentError('Le mot de passe actuel est incorrect.');
      }

      ValidationChamps.verifierMotDePasse(nouveauMotDePasse);
      ValidationChamps.verifierConfirmationMotDePasse(
        nouveauMotDePasse,
        confirmationMotDePasse,
      );

      if (SecuriteMotDePasse.verifier(
        nouveauMotDePasse,
        utilisateur.motDePasse,
      )) {
        throw ArgumentError(
          'Le nouveau mot de passe doit être différent de l\'actuel.',
        );
      }

      final utilisateurModifie = utilisateur.copyWith(
        motDePasse: SecuriteMotDePasse.hasher(nouveauMotDePasse),
      );

      final resultat = await _depotProfil.modifier(utilisateurModifie);
      await _serviceNotification.notifierMotDePasseChange(
        idUtilisateur: idUtilisateur,
      );
      return resultat;
    });
  }

  Future<void> supprimerCompte({
    required int idUtilisateur,
    required int idUtilisateurCourant,
    required String motDePasse,
  }) {
    return GestionErreurs.executer(() async {
      Autorisation.verifierProprietaire(
        idUtilisateurCourant: idUtilisateurCourant,
        idUtilisateurCible: idUtilisateur,
        utilisateurCourant:
            await _obtenirUtilisateurOuErreur(idUtilisateurCourant),
      );

      final utilisateur = await _obtenirUtilisateurOuErreur(idUtilisateur);

      if (!SecuriteMotDePasse.verifier(motDePasse, utilisateur.motDePasse)) {
        throw ArgumentError('Le mot de passe est incorrect.');
      }

      final nombreFestivals =
          await _depotProfil.compterFestivalsOrganisateur(idUtilisateur);
      if (nombreFestivals > 0) {
        throw ArgumentError(
          'Supprimez vos festivals avant de supprimer votre compte.',
        );
      }

      await _depotProfil.supprimerFavorisUtilisateur(idUtilisateur);
      await _serviceNotification.notifierCompteSupprime(
        idUtilisateur: idUtilisateur,
      );
      await _depotNotification.supprimerParUtilisateur(idUtilisateur);
      await _depotProfil.supprimer(idUtilisateur);
    });
  }

  Future<List<Utilisateur>> listerUtilisateurs({
    required int idUtilisateurCourant,
  }) {
    return GestionErreurs.executer(() async {
      await _verifierAdministrateur(idUtilisateurCourant);
      return _depotProfil.listerUtilisateurs();
    });
  }

  Future<List<Festival>> listerFestivalsEnAttente({
    required int idUtilisateurCourant,
  }) {
    return GestionErreurs.executer(() async {
      await _verifierAdministrateur(idUtilisateurCourant);
      return _depotProfil.listerFestivalsEnAttente();
    });
  }

  Future<List<Festival>> listerFestivalsOrganisateur({
    required int idOrganisateur,
    required int idUtilisateurCourant,
  }) {
    return GestionErreurs.executer(() async {
      final utilisateurCourant =
          await _obtenirUtilisateurOuErreur(idUtilisateurCourant);
      Autorisation.verifierOrganisateurOuAdministrateur(utilisateurCourant);
      if (!Autorisation.estAdministrateur(utilisateurCourant) &&
          idOrganisateur != idUtilisateurCourant) {
        throw ArgumentError(
          'Vous ne pouvez consulter que vos propres festivals.',
        );
      }
      return _depotProfil.listerFestivalsOrganisateur(idOrganisateur);
    });
  }

  Future<List<Utilisateur>> listerDemandesOrganisateur({
    required int idUtilisateurCourant,
  }) {
    return GestionErreurs.executer(() async {
      await _verifierAdministrateur(idUtilisateurCourant);
      return _depotProfil.listerDemandesOrganisateur();
    });
  }

  Future<Utilisateur> approuverDemandeOrganisateur({
    required int idUtilisateur,
    required int idUtilisateurCourant,
  }) {
    return GestionErreurs.executer(() async {
      await _verifierAdministrateur(idUtilisateurCourant);
      final utilisateur = await _obtenirUtilisateurOuErreur(idUtilisateur);

      if (utilisateur.statutDemandeOrganisateur !=
          StatutDemandeOrganisateur.enAttente) {
        throw ArgumentError('Cette demande n\'est plus en attente.');
      }

      final utilisateurApprouve = utilisateur.copyWith(
        role: RoleUtilisateur.organisateur,
        statutDemandeOrganisateur: StatutDemandeOrganisateur.accepte,
      );

      final resultat = await _depotProfil.modifier(utilisateurApprouve);
      await _serviceNotification.notifierDemandeOrganisateurApprouvee(
        idUtilisateur: idUtilisateur,
      );
      return resultat;
    });
  }

  Future<Utilisateur> refuserDemandeOrganisateur({
    required int idUtilisateur,
    required int idUtilisateurCourant,
  }) {
    return GestionErreurs.executer(() async {
      await _verifierAdministrateur(idUtilisateurCourant);
      final utilisateur = await _obtenirUtilisateurOuErreur(idUtilisateur);

      if (utilisateur.statutDemandeOrganisateur !=
          StatutDemandeOrganisateur.enAttente) {
        throw ArgumentError('Cette demande n\'est plus en attente.');
      }

      final utilisateurRefuse = utilisateur.copyWith(
        roleDemande: null,
        statutDemandeOrganisateur: StatutDemandeOrganisateur.refuse,
      );

      final resultat = await _depotProfil.modifier(utilisateurRefuse);
      await _serviceNotification.notifierDemandeOrganisateurRefusee(
        idUtilisateur: idUtilisateur,
      );
      return resultat;
    });
  }

  Future<void> validerFestival({
    required int idFestival,
    required int idUtilisateurCourant,
  }) {
    return GestionErreurs.executer(() async {
      await _verifierAdministrateur(idUtilisateurCourant);
      final festival = await _obtenirFestivalOuErreur(idFestival);

      await _depotProfil.mettreAJourStatutFestival(
        idFestival: idFestival,
        statut: StatutFestival.valide,
        motifRefus: null,
      );

      await _serviceNotification.notifierFestivalApprouve(
        idOrganisateur: festival.idOrganisateur,
        nomFestival: festival.nom,
        idFestival: idFestival,
      );
    });
  }

  Future<void> refuserFestival({
    required int idFestival,
    required int idUtilisateurCourant,
    String? motifRefus,
  }) {
    return GestionErreurs.executer(() async {
      await _verifierAdministrateur(idUtilisateurCourant);
      final festival = await _obtenirFestivalOuErreur(idFestival);
      final motifNormalise = motifRefus?.trim();

      await _depotProfil.mettreAJourStatutFestival(
        idFestival: idFestival,
        statut: StatutFestival.refuse,
        motifRefus: motifNormalise?.isEmpty == true ? null : motifNormalise,
      );

      await _serviceNotification.notifierFestivalRefuse(
        idOrganisateur: festival.idOrganisateur,
        nomFestival: festival.nom,
        idFestival: idFestival,
        motifRefus: motifNormalise,
      );
    });
  }

  Future<Festival> _obtenirFestivalOuErreur(int idFestival) async {
    final festival = await _depotProfil.obtenirFestivalParId(idFestival);
    if (festival == null) {
      throw ArgumentError('Festival introuvable.');
    }
    return festival;
  }

  Future<DonneesProfil> _construireDonneesProfil(int idUtilisateur) async {
    final utilisateur = await _obtenirUtilisateurOuErreur(idUtilisateur);
    final statistiques = await _construireStatistiques(utilisateur);
    return DonneesProfil(
      utilisateur: utilisateur,
      statistiques: statistiques,
    );
  }

  Future<void> _verifierAccesProfil({
    required int idUtilisateur,
    required int idUtilisateurCourant,
  }) async {
    Autorisation.verifierProprietaire(
      idUtilisateurCourant: idUtilisateurCourant,
      idUtilisateurCible: idUtilisateur,
      utilisateurCourant:
          await _obtenirUtilisateurOuErreur(idUtilisateurCourant),
    );
  }

  Future<void> _verifierAdministrateur(int idUtilisateurCourant) async {
    Autorisation.verifierAdministrateur(
      await _obtenirUtilisateurOuErreur(idUtilisateurCourant),
    );
  }

  Future<StatistiquesProfil> _construireStatistiques(
    Utilisateur utilisateur,
  ) async {
    final id = utilisateur.id!;

    final nombreFavoris = await _depotProfil.compterFavorisUtilisateur(id);

    if (utilisateur.role == RoleUtilisateur.organisateur ||
        utilisateur.role == RoleUtilisateur.administrateur) {
      final nombreFestivals =
          await _depotProfil.compterFestivalsOrganisateur(id);
      final nombreFestivalsEnAttente =
          await _depotProfil.compterFestivalsOrganisateurParStatut(
        idOrganisateur: id,
        statut: StatutFestival.enAttente,
      );
      final nombreFestivalsValides =
          await _depotProfil.compterFestivalsOrganisateurParStatut(
        idOrganisateur: id,
        statut: StatutFestival.valide,
      );

      var statistiques = StatistiquesProfil(
        nombreFavoris: nombreFavoris,
        nombreFestivals: nombreFestivals,
        nombreFestivalsEnAttente: nombreFestivalsEnAttente,
        nombreFestivalsValides: nombreFestivalsValides,
      );

      if (utilisateur.role == RoleUtilisateur.administrateur) {
        final nombreUtilisateurs = await _depotProfil.compterUtilisateurs();
        final nombreFestivalsAValider =
            await _depotProfil.compterFestivalsEnAttente();
        final nombreFestivalsTotal = await _depotProfil.compterFestivalsTotal();
        final nombreDemandesOrganisateurEnAttente =
            await _depotProfil.compterDemandesOrganisateurEnAttente();

        statistiques = StatistiquesProfil(
          nombreFavoris: nombreFavoris,
          nombreFestivals: nombreFestivals,
          nombreFestivalsEnAttente: nombreFestivalsEnAttente,
          nombreFestivalsValides: nombreFestivalsValides,
          nombreUtilisateurs: nombreUtilisateurs,
          nombreFestivalsAValider: nombreFestivalsAValider,
          nombreFestivalsTotal: nombreFestivalsTotal,
          nombreDemandesOrganisateurEnAttente:
              nombreDemandesOrganisateurEnAttente,
        );
      }

      return statistiques;
    }

    return StatistiquesProfil(nombreFavoris: nombreFavoris);
  }

  Future<Utilisateur> _obtenirUtilisateurOuErreur(int id) async {
    final utilisateur = await _depotProfil.obtenirParId(id);
    if (utilisateur == null) {
      throw ArgumentError('Utilisateur introuvable.');
    }
    return utilisateur;
  }

  Future<void> _verifierEmailUnique(String email, {required int idExclu}) async {
    final utilisateur = await _depotProfil.obtenirParEmail(email);
    if (utilisateur != null && utilisateur.id != idExclu) {
      throw ArgumentError('Cet email est déjà utilisé.');
    }
  }
}
