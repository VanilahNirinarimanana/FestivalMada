import 'package:festivalmada/features/authentification/repositories/depot_authentification.dart';
import 'package:festivalmada/features/authentification/services/securite_mot_de_passe.dart';
import 'package:festivalmada/shared/models/utilisateur.dart';
import 'package:festivalmada/shared/utils/enumerations.dart';

class ServiceAuthentification {
  ServiceAuthentification({DepotAuthentification? depotAuthentification})
      : _depotAuthentification =
            depotAuthentification ?? DepotAuthentification();

  static final RegExp _formatEmail = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  final DepotAuthentification _depotAuthentification;

  Future<Utilisateur> inscription({
    required String nom,
    required String prenom,
    required String email,
    required String motDePasse,
    required String confirmationMotDePasse,
    required RoleUtilisateur role,
  }) async {
    final emailNormalise = _normaliserEmail(email);
    _verifierNom(nom);
    _verifierPrenom(prenom);
    _verifierFormatEmail(emailNormalise);
    _verifierMotDePasse(motDePasse);
    _verifierConfirmationMotDePasse(motDePasse, confirmationMotDePasse);
    _verifierRole(role);

    if (await _depotAuthentification.emailExiste(emailNormalise)) {
      throw ArgumentError('Cet email est déjà utilisé.');
    }

    final utilisateur = Utilisateur(
      nom: nom.trim(),
      prenom: prenom.trim(),
      email: emailNormalise,
      motDePasse: SecuriteMotDePasse.hasher(motDePasse),
      role: role,
      dateCreation: DateTime.now(),
    );

    return _depotAuthentification.creerCompte(utilisateur);
  }

  Future<Utilisateur> connexion({
    required String email,
    required String motDePasse,
  }) async {
    final emailNormalise = _normaliserEmail(email);
    _verifierFormatEmail(emailNormalise);
    _verifierMotDePasseObligatoire(motDePasse);

    return _depotAuthentification.connexion(
      emailNormalise,
      SecuriteMotDePasse.hasher(motDePasse),
    );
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

  void _verifierMotDePasseObligatoire(String motDePasse) {
    if (motDePasse.trim().isEmpty) {
      throw ArgumentError('Le mot de passe est obligatoire.');
    }
  }

  void _verifierMotDePasse(String motDePasse) {
    _verifierMotDePasseObligatoire(motDePasse);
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

  void _verifierRole(RoleUtilisateur role) {
    if (role == RoleUtilisateur.administrateur) {
      throw ArgumentError('Ce rôle ne peut pas être sélectionné.');
    }
  }
}
