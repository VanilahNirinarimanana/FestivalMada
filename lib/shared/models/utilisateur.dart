import 'package:festivalmada/shared/utils/enumerations.dart';

class Utilisateur {
  const Utilisateur({
    this.id,
    required this.nom,
    required this.prenom,
    required this.email,
    required this.motDePasse,
    required this.role,
    required this.dateCreation,
    this.photoProfil,
  });

  static const Object _sentinelle = Object();

  final int? id;
  final String nom;
  final String prenom;
  final String email;
  final String motDePasse;
  final RoleUtilisateur role;
  final DateTime dateCreation;
  final String? photoProfil;

  Utilisateur copyWith({
    int? id,
    String? nom,
    String? prenom,
    String? email,
    String? motDePasse,
    RoleUtilisateur? role,
    DateTime? dateCreation,
    Object? photoProfil = _sentinelle,
  }) {
    return Utilisateur(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      prenom: prenom ?? this.prenom,
      email: email ?? this.email,
      motDePasse: motDePasse ?? this.motDePasse,
      role: role ?? this.role,
      dateCreation: dateCreation ?? this.dateCreation,
      photoProfil: photoProfil == _sentinelle
          ? this.photoProfil
          : photoProfil as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nom': nom,
      'prenom': prenom,
      'email': email,
      'mot_de_passe': motDePasse,
      'role': role.valeur,
      'date_creation': dateCreation.toIso8601String(),
      'photo_profil': photoProfil,
    };
  }

  factory Utilisateur.fromMap(Map<String, dynamic> map) {
    return Utilisateur(
      id: map['id'] as int?,
      nom: map['nom'] as String,
      prenom: map['prenom'] as String,
      email: map['email'] as String,
      motDePasse: map['mot_de_passe'] as String,
      role: RoleUtilisateur.depuisValeur(map['role'] as String),
      dateCreation: DateTime.parse(map['date_creation'] as String),
      photoProfil: map['photo_profil'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nom': nom,
      'prenom': prenom,
      'email': email,
      'motDePasse': motDePasse,
      'role': role.valeur,
      'dateCreation': dateCreation.toIso8601String(),
      'photoProfil': photoProfil,
    };
  }

  factory Utilisateur.fromJson(Map<String, dynamic> json) {
    return Utilisateur(
      id: json['id'] as int?,
      nom: json['nom'] as String,
      prenom: json['prenom'] as String,
      email: json['email'] as String,
      motDePasse: json['motDePasse'] as String,
      role: RoleUtilisateur.depuisValeur(json['role'] as String),
      dateCreation: DateTime.parse(json['dateCreation'] as String),
      photoProfil: json['photoProfil'] as String?,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is Utilisateur &&
        other.id == id &&
        other.nom == nom &&
        other.prenom == prenom &&
        other.email == email &&
        other.motDePasse == motDePasse &&
        other.role == role &&
        other.dateCreation == dateCreation &&
        other.photoProfil == photoProfil;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      nom,
      prenom,
      email,
      motDePasse,
      role,
      dateCreation,
      photoProfil,
    );
  }

  @override
  String toString() {
    return 'Utilisateur(id: $id, nom: $nom, prenom: $prenom, email: $email, role: $role, dateCreation: $dateCreation)';
  }
}
