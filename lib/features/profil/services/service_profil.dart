import 'package:festivalmada/features/authentification/services/securite_mot_de_passe.dart';
import 'package:festivalmada/features/profil/repositories/depot_profil.dart';
import 'package:festivalmada/features/profil/services/donnees_profil.dart';
import 'package:festivalmada/shared/models/festival.dart';
import 'package:festivalmada/shared/models/utilisateur.dart';
import 'package:festivalmada/shared/utils/enumerations.dart';

class ServiceProfil {
  ServiceProfil({DepotProfil? depotProfil})
      : _depotProfil = depotProfil ?? DepotProfil();

  static final RegExp _formatEmail = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  final DepotProfil _depotProfil;

  Future<DonneesProfil> obtenirProfil(int idUtilisateur) async {
    final utilisateur = await _depotProfil.obtenirParId(idUtilisateur);
    if (utilisateur == null) {
      throw ArgumentError('Utilisateur introuvable.');
    }

    final statistiques = await _construireStatistiques(utilisateur);
    return DonneesProfil(
      utilisateur: utilisateur,
      statistiques: statistiques,
    );
  }

  Future<Utilisateur> mettreAJourProfil({
    required int idUtilisateur,
    required String nom,
    required String prenom,
    required String email,
  }) async {
    final utilisateur = await _obtenirUtilisateurOuErreur(idUtilisateur);
    final emailNormalise = _normaliserEmail(email);

    _verifierNom(nom);
    _verifierPrenom(prenom);
    _verifierFormatEmail(emailNormalise);
    await _verifierEmailUnique(emailNormalise, idExclu: idUtilisateur);

    final utilisateurModifie = utilisateur.copyWith(
      nom: nom.trim(),
      prenom: prenom.trim(),
      email: emailNormalise,
    );

    return _depotProfil.modifier(utilisateurModifie);
  }

  Future<Utilisateur> mettreAJourPhotoProfil({
    required int idUtilisateur,
    required String? photoProfil,
  }) async {
    final utilisateur = await _obtenirUtilisateurOuErreur(idUtilisateur);
    final photoNormalisee = photoProfil?.trim();

    final utilisateurModifie = utilisateur.copyWith(
      photoProfil: photoNormalisee?.isEmpty == true ? null : photoNormalisee,
    );

    return _depotProfil.modifier(utilisateurModifie);
  }

  Future<Utilisateur> changerMotDePasse({
    required int idUtilisateur,
    required String motDePasseActuel,
    required String nouveauMotDePasse,
    required String confirmationMotDePasse,
  }) async {
    final utilisateur = await _obtenirUtilisateurOuErreur(idUtilisateur);

    if (!SecuriteMotDePasse.verifier(
      motDePasseActuel,
      utilisateur.motDePasse,
    )) {
      throw ArgumentError('Le mot de passe actuel est incorrect.');
    }

    _verifierMotDePasse(nouveauMotDePasse);
    _verifierConfirmationMotDePasse(nouveauMotDePasse, confirmationMotDePasse);

    final utilisateurModifie = utilisateur.copyWith(
      motDePasse: SecuriteMotDePasse.hasher(nouveauMotDePasse),
    );

    return _depotProfil.modifier(utilisateurModifie);
  }

  Future<void> supprimerCompte({
    required int idUtilisateur,
    required String motDePasse,
  }) async {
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
    await _depotProfil.supprimer(idUtilisateur);
  }

  Future<List<Utilisateur>> listerUtilisateurs() {
    return _depotProfil.listerUtilisateurs();
  }

  Future<List<Festival>> listerFestivalsEnAttente() {
    return _depotProfil.listerFestivalsEnAttente();
  }

  Future<List<Festival>> listerFestivalsOrganisateur(int idOrganisateur) {
    return _depotProfil.listerFestivalsOrganisateur(idOrganisateur);
  }

  Future<void> validerFestival(int idFestival) {
    return _depotProfil.mettreAJourStatutFestival(
      idFestival: idFestival,
      statut: StatutFestival.valide,
    );
  }

  Future<void> refuserFestival(int idFestival) {
    return _depotProfil.mettreAJourStatutFestival(
      idFestival: idFestival,
      statut: StatutFestival.refuse,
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

        statistiques = StatistiquesProfil(
          nombreFavoris: nombreFavoris,
          nombreFestivals: nombreFestivals,
          nombreFestivalsEnAttente: nombreFestivalsEnAttente,
          nombreFestivalsValides: nombreFestivalsValides,
          nombreUtilisateurs: nombreUtilisateurs,
          nombreFestivalsAValider: nombreFestivalsAValider,
          nombreFestivalsTotal: nombreFestivalsTotal,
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

  String _normaliserEmail(String email) {
    return email.trim().toLowerCase();
  }

  void _verifierNom(String nom) {
    if (nom.trim().isEmpty) {
      throw ArgumentError('Le nom est obligatoire.');
    }
  }

  void _verifierPrenom(String prenom) {
    if (prenom.trim().isEmpty) {
      throw ArgumentError('Le prénom est obligatoire.');
    }
  }

  void _verifierFormatEmail(String email) {
    if (email.isEmpty) {
      throw ArgumentError('L\'email est obligatoire.');
    }
    if (!_formatEmail.hasMatch(email)) {
      throw ArgumentError('Le format de l\'email est invalide.');
    }
  }

  void _verifierMotDePasse(String motDePasse) {
    if (motDePasse.trim().isEmpty) {
      throw ArgumentError('Le mot de passe est obligatoire.');
    }
    if (motDePasse.length < 6) {
      throw ArgumentError(
        'Le mot de passe doit contenir au moins 6 caractères.',
      );
    }
  }

  void _verifierConfirmationMotDePasse(
    String motDePasse,
    String confirmationMotDePasse,
  ) {
    if (confirmationMotDePasse.trim().isEmpty) {
      throw ArgumentError('La confirmation du mot de passe est obligatoire.');
    }
    if (motDePasse != confirmationMotDePasse) {
      throw ArgumentError('Les mots de passe ne correspondent pas.');
    }
  }

  Future<void> _verifierEmailUnique(String email, {required int idExclu}) async {
    final utilisateur = await _depotProfil.obtenirParEmail(email);
    if (utilisateur != null && utilisateur.id != idExclu) {
      throw ArgumentError('Cet email est déjà utilisé.');
    }
  }
}
