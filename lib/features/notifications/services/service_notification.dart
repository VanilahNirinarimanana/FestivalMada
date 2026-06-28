import 'package:festivalmada/features/authentification/repositories/depot_utilisateur.dart';
import 'package:festivalmada/features/notifications/repositories/depot_notification.dart';
import 'package:festivalmada/features/notifications/services/notificateur_notifications.dart';
import 'package:festivalmada/shared/models/notification_utilisateur.dart';
import 'package:festivalmada/shared/utils/enumerations.dart';
import 'package:festivalmada/shared/utils/gestion_erreurs.dart';

class ServiceNotification {
  ServiceNotification({
    DepotNotification? depotNotification,
    DepotUtilisateur? depotUtilisateur,
    NotificateurNotifications? notificateur,
  })  : _depotNotification = depotNotification ?? DepotNotification(),
        _depotUtilisateur = depotUtilisateur ?? DepotUtilisateur(),
        _notificateur = notificateur ?? NotificateurNotifications.instance;

  final DepotNotification _depotNotification;
  final DepotUtilisateur _depotUtilisateur;
  final NotificateurNotifications _notificateur;

  Future<List<NotificationUtilisateur>> obtenirParUtilisateur(
    int idUtilisateur,
  ) {
    return GestionErreurs.executer(
      () => _depotNotification.obtenirParUtilisateur(idUtilisateur),
    );
  }

  Future<int> compterNonLues(int idUtilisateur) {
    return GestionErreurs.executer(
      () => _depotNotification.compterNonLues(idUtilisateur),
    );
  }

  Future<void> marquerCommeLu({
    required int id,
    required int idUtilisateur,
  }) {
    return GestionErreurs.executer(() async {
      await _depotNotification.marquerCommeLu(id, idUtilisateur);
      _notificateur.signalerChangement();
    });
  }

  Future<void> marquerToutesCommeLues({required int idUtilisateur}) {
    return GestionErreurs.executer(() async {
      await _depotNotification.marquerToutesCommeLues(idUtilisateur);
      _notificateur.signalerChangement();
    });
  }

  Future<void> supprimer({
    required int id,
    required int idUtilisateur,
  }) {
    return GestionErreurs.executer(() async {
      await _depotNotification.supprimer(id, idUtilisateur);
      _notificateur.signalerChangement();
    });
  }

  Future<void> notifierDemandeOrganisateurSoumise({
    required int idUtilisateur,
    required String prenom,
    required String nom,
  }) {
    return _creerPourUtilisateur(
      idUtilisateur: idUtilisateur,
      type: TypeNotification.demandeOrganisateurSoumise,
      titre: 'Demande organisateur soumise',
      message:
          'Votre demande d\'accès organisateur a été enregistrée. '
          'Un administrateur l\'examinera prochainement.',
      idReference: idUtilisateur,
    );
  }

  Future<void> notifierAdministrateursDemandeOrganisateur({
    required int idDemandeur,
    required String prenom,
    required String nom,
    required String email,
  }) {
    return _notifierAdministrateurs(
      type: TypeNotification.demandeOrganisateurSoumise,
      titre: 'Nouvelle demande organisateur',
      message:
          '$prenom $nom ($email) a demandé un accès organisateur.',
      idReference: idDemandeur,
    );
  }

  Future<void> notifierDemandeOrganisateurApprouvee({
    required int idUtilisateur,
  }) {
    return _creerPourUtilisateur(
      idUtilisateur: idUtilisateur,
      type: TypeNotification.demandeOrganisateurApprouvee,
      titre: 'Compte organisateur accepté',
      message: 'Votre demande d\'accès organisateur a été acceptée.',
      idReference: idUtilisateur,
    );
  }

  Future<void> notifierDemandeOrganisateurRefusee({
    required int idUtilisateur,
  }) {
    return _creerPourUtilisateur(
      idUtilisateur: idUtilisateur,
      type: TypeNotification.demandeOrganisateurRefusee,
      titre: 'Compte organisateur refusé',
      message: 'Votre demande d\'accès organisateur a été refusée.',
      idReference: idUtilisateur,
    );
  }

  Future<void> notifierFestivalSoumis({
    required int idOrganisateur,
    required String nomFestival,
    required int idFestival,
  }) {
    return _creerPourUtilisateur(
      idUtilisateur: idOrganisateur,
      type: TypeNotification.festivalSoumis,
      titre: 'Festival soumis',
      message:
          'Votre festival « $nomFestival » a été soumis et est en attente '
          'de validation.',
      idReference: idFestival,
    );
  }

  Future<void> notifierFestivalApprouve({
    required int idOrganisateur,
    required String nomFestival,
    required int idFestival,
  }) {
    return _creerPourUtilisateur(
      idUtilisateur: idOrganisateur,
      type: TypeNotification.festivalApprouve,
      titre: 'Festival approuvé',
      message:
          'Votre festival « $nomFestival » a été approuvé et est '
          'maintenant visible sur l\'accueil.',
      idReference: idFestival,
    );
  }

  Future<void> notifierFestivalRefuse({
    required int idOrganisateur,
    required String nomFestival,
    required int idFestival,
    String? motifRefus,
  }) {
    var message = 'Votre festival « $nomFestival » a été refusé.';
    if (motifRefus != null && motifRefus.trim().isNotEmpty) {
      message = '$message\n\nMotif : ${motifRefus.trim()}';
    }
    return _creerPourUtilisateur(
      idUtilisateur: idOrganisateur,
      type: TypeNotification.festivalRefuse,
      titre: 'Festival refusé',
      message: message,
      idReference: idFestival,
    );
  }

  Future<void> notifierFestivalModifie({
    required int idOrganisateur,
    required String nomFestival,
    required int idFestival,
  }) {
    return _creerPourUtilisateur(
      idUtilisateur: idOrganisateur,
      type: TypeNotification.festivalModifie,
      titre: 'Festival modifié',
      message: 'Votre festival « $nomFestival » a été mis à jour.',
      idReference: idFestival,
    );
  }

  Future<void> notifierFestivalSupprime({
    required int idOrganisateur,
    required String nomFestival,
    required bool parAdministrateur,
  }) {
    final message = parAdministrateur
        ? 'Votre festival « $nomFestival » a été supprimé par un administrateur.'
        : 'Votre festival « $nomFestival » a été supprimé.';
    return _creerPourUtilisateur(
      idUtilisateur: idOrganisateur,
      type: TypeNotification.festivalSupprime,
      titre: 'Festival supprimé',
      message: message,
    );
  }

  Future<void> notifierProgrammeAjoute({
    required int idOrganisateur,
    required String titreProgramme,
    required String nomFestival,
    required int idProgramme,
  }) {
    return _creerPourUtilisateur(
      idUtilisateur: idOrganisateur,
      type: TypeNotification.programmeAjoute,
      titre: 'Programme ajouté',
      message:
          'Le programme « $titreProgramme » a été ajouté au festival '
          '« $nomFestival ».',
      idReference: idProgramme,
    );
  }

  Future<void> notifierProgrammeModifie({
    required int idOrganisateur,
    required String titreProgramme,
    required String nomFestival,
    required int idProgramme,
  }) {
    return _creerPourUtilisateur(
      idUtilisateur: idOrganisateur,
      type: TypeNotification.programmeModifie,
      titre: 'Programme modifié',
      message:
          'Le programme « $titreProgramme » du festival « $nomFestival » '
          'a été mis à jour.',
      idReference: idProgramme,
    );
  }

  Future<void> notifierProgrammeSupprime({
    required int idOrganisateur,
    required String titreProgramme,
    required String nomFestival,
  }) {
    return _creerPourUtilisateur(
      idUtilisateur: idOrganisateur,
      type: TypeNotification.programmeSupprime,
      titre: 'Programme supprimé',
      message:
          'Le programme « $titreProgramme » a été retiré du festival '
          '« $nomFestival ».',
    );
  }

  Future<void> notifierCompteSupprime({required int idUtilisateur}) {
    return _creerPourUtilisateur(
      idUtilisateur: idUtilisateur,
      type: TypeNotification.compteSupprime,
      titre: 'Compte supprimé',
      message: 'Votre compte FestivalMada a été supprimé avec succès.',
      idReference: idUtilisateur,
    );
  }

  Future<void> notifierMotDePasseChange({required int idUtilisateur}) {
    return _creerPourUtilisateur(
      idUtilisateur: idUtilisateur,
      type: TypeNotification.motDePasseChange,
      titre: 'Mot de passe modifié',
      message: 'Votre mot de passe a été modifié avec succès.',
      idReference: idUtilisateur,
    );
  }

  Future<void> notifierProfilModifie({required int idUtilisateur}) {
    return _creerPourUtilisateur(
      idUtilisateur: idUtilisateur,
      type: TypeNotification.profilModifie,
      titre: 'Profil mis à jour',
      message: 'Vos informations de profil ont été mises à jour.',
      idReference: idUtilisateur,
    );
  }

  Future<void> notifierAdministrateursFestivalSoumis({
    required String nomFestival,
    required int idFestival,
    required String nomOrganisateur,
  }) {
    return _notifierAdministrateurs(
      type: TypeNotification.festivalSoumis,
      titre: 'Nouveau festival soumis',
      message:
          '$nomOrganisateur a soumis le festival « $nomFestival » pour validation.',
      idReference: idFestival,
    );
  }

  Future<void> _creerPourUtilisateur({
    required int idUtilisateur,
    required TypeNotification type,
    required String titre,
    required String message,
    int? idReference,
  }) async {
    await _depotNotification.ajouter(
      NotificationUtilisateur(
        idUtilisateur: idUtilisateur,
        type: type,
        titre: titre,
        message: message,
        lu: false,
        dateCreation: DateTime.now(),
        idReference: idReference,
      ),
    );
    _notificateur.signalerChangement();
  }

  Future<void> _notifierAdministrateurs({
    required TypeNotification type,
    required String titre,
    required String message,
    int? idReference,
  }) async {
    final utilisateurs = await _depotUtilisateur.obtenirTous();
    for (final utilisateur in utilisateurs) {
      if (utilisateur.role == RoleUtilisateur.administrateur &&
          utilisateur.id != null) {
        await _creerPourUtilisateur(
          idUtilisateur: utilisateur.id!,
          type: type,
          titre: titre,
          message: message,
          idReference: idReference,
        );
      }
    }
  }
}
