import 'package:festivalmada/shared/utils/enumerations.dart';

class Festival {
  const Festival({
    this.id,
    required this.nom,
    this.description,
    required this.dateDebut,
    required this.dateFin,
    required this.lieu,
    this.image,
    required this.statut,
    required this.idRegion,
    required this.idCategorie,
    required this.idOrganisateur,
    required this.dateCreation,
    this.dateModification,
    this.motifRefus,
  });

  static const Object _sentinelle = Object();

  final int? id;
  final String nom;
  final String? description;
  final DateTime dateDebut;
  final DateTime dateFin;
  final String lieu;
  final String? image;
  final StatutFestival statut;
  final int idRegion;
  final int idCategorie;
  final int idOrganisateur;
  final DateTime dateCreation;
  final DateTime? dateModification;
  final String? motifRefus;

  Festival copyWith({
    int? id,
    String? nom,
    Object? description = _sentinelle,
    DateTime? dateDebut,
    DateTime? dateFin,
    String? lieu,
    Object? image = _sentinelle,
    StatutFestival? statut,
    int? idRegion,
    int? idCategorie,
    int? idOrganisateur,
    DateTime? dateCreation,
    Object? dateModification = _sentinelle,
    Object? motifRefus = _sentinelle,
  }) {
    return Festival(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      description: description == _sentinelle
          ? this.description
          : description as String?,
      dateDebut: dateDebut ?? this.dateDebut,
      dateFin: dateFin ?? this.dateFin,
      lieu: lieu ?? this.lieu,
      image: image == _sentinelle ? this.image : image as String?,
      statut: statut ?? this.statut,
      idRegion: idRegion ?? this.idRegion,
      idCategorie: idCategorie ?? this.idCategorie,
      idOrganisateur: idOrganisateur ?? this.idOrganisateur,
      dateCreation: dateCreation ?? this.dateCreation,
      dateModification: dateModification == _sentinelle
          ? this.dateModification
          : dateModification as DateTime?,
      motifRefus:
          motifRefus == _sentinelle ? this.motifRefus : motifRefus as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nom': nom,
      'description': description,
      'date_debut': dateDebut.toIso8601String(),
      'date_fin': dateFin.toIso8601String(),
      'lieu': lieu,
      'image': image,
      'statut': statut.valeur,
      'id_region': idRegion,
      'id_categorie': idCategorie,
      'id_organisateur': idOrganisateur,
      'date_creation': dateCreation.toIso8601String(),
      'date_modification': dateModification?.toIso8601String(),
      'motif_refus': motifRefus,
    };
  }

  factory Festival.fromMap(Map<String, dynamic> map) {
    return Festival(
      id: map['id'] as int?,
      nom: map['nom'] as String,
      description: map['description'] as String?,
      dateDebut: DateTime.parse(map['date_debut'] as String),
      dateFin: DateTime.parse(map['date_fin'] as String),
      lieu: map['lieu'] as String,
      image: map['image'] as String?,
      statut: StatutFestival.depuisValeur(map['statut'] as String),
      idRegion: map['id_region'] as int,
      idCategorie: map['id_categorie'] as int,
      idOrganisateur: map['id_organisateur'] as int,
      dateCreation: DateTime.parse(map['date_creation'] as String),
      dateModification: map['date_modification'] != null
          ? DateTime.parse(map['date_modification'] as String)
          : null,
      motifRefus: map['motif_refus'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nom': nom,
      'description': description,
      'dateDebut': dateDebut.toIso8601String(),
      'dateFin': dateFin.toIso8601String(),
      'lieu': lieu,
      'image': image,
      'statut': statut.valeur,
      'idRegion': idRegion,
      'idCategorie': idCategorie,
      'idOrganisateur': idOrganisateur,
      'dateCreation': dateCreation.toIso8601String(),
      'dateModification': dateModification?.toIso8601String(),
      'motifRefus': motifRefus,
    };
  }

  factory Festival.fromJson(Map<String, dynamic> json) {
    return Festival(
      id: json['id'] as int?,
      nom: json['nom'] as String,
      description: json['description'] as String?,
      dateDebut: DateTime.parse(json['dateDebut'] as String),
      dateFin: DateTime.parse(json['dateFin'] as String),
      lieu: json['lieu'] as String,
      image: json['image'] as String?,
      statut: StatutFestival.depuisValeur(json['statut'] as String),
      idRegion: json['idRegion'] as int,
      idCategorie: json['idCategorie'] as int,
      idOrganisateur: json['idOrganisateur'] as int,
      dateCreation: DateTime.parse(json['dateCreation'] as String),
      dateModification: json['dateModification'] != null
          ? DateTime.parse(json['dateModification'] as String)
          : null,
      motifRefus: json['motifRefus'] as String?,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is Festival &&
        other.id == id &&
        other.nom == nom &&
        other.description == description &&
        other.dateDebut == dateDebut &&
        other.dateFin == dateFin &&
        other.lieu == lieu &&
        other.image == image &&
        other.statut == statut &&
        other.idRegion == idRegion &&
        other.idCategorie == idCategorie &&
        other.idOrganisateur == idOrganisateur &&
        other.dateCreation == dateCreation &&
        other.dateModification == dateModification &&
        other.motifRefus == motifRefus;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      nom,
      description,
      dateDebut,
      dateFin,
      lieu,
      image,
      statut,
      idRegion,
      idCategorie,
      idOrganisateur,
      dateCreation,
      dateModification,
      motifRefus,
    );
  }

  @override
  String toString() {
    return 'Festival(id: $id, nom: $nom, statut: $statut, lieu: $lieu, idRegion: $idRegion, idCategorie: $idCategorie, idOrganisateur: $idOrganisateur)';
  }
}
