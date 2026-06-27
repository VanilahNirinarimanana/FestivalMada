class Programme {
  const Programme({
    this.id,
    required this.titre,
    this.description,
    required this.heureDebut,
    required this.heureFin,
    required this.idFestival,
  });

  static const Object _sentinelle = Object();

  final int? id;
  final String titre;
  final String? description;
  final DateTime heureDebut;
  final DateTime heureFin;
  final int idFestival;

  Programme copyWith({
    int? id,
    String? titre,
    Object? description = _sentinelle,
    DateTime? heureDebut,
    DateTime? heureFin,
    int? idFestival,
  }) {
    return Programme(
      id: id ?? this.id,
      titre: titre ?? this.titre,
      description: description == _sentinelle
          ? this.description
          : description as String?,
      heureDebut: heureDebut ?? this.heureDebut,
      heureFin: heureFin ?? this.heureFin,
      idFestival: idFestival ?? this.idFestival,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'titre': titre,
      'description': description,
      'heure_debut': heureDebut.toIso8601String(),
      'heure_fin': heureFin.toIso8601String(),
      'id_festival': idFestival,
    };
  }

  factory Programme.fromMap(Map<String, dynamic> map) {
    return Programme(
      id: map['id'] as int?,
      titre: map['titre'] as String,
      description: map['description'] as String?,
      heureDebut: DateTime.parse(map['heure_debut'] as String),
      heureFin: DateTime.parse(map['heure_fin'] as String),
      idFestival: map['id_festival'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'titre': titre,
      'description': description,
      'heureDebut': heureDebut.toIso8601String(),
      'heureFin': heureFin.toIso8601String(),
      'idFestival': idFestival,
    };
  }

  factory Programme.fromJson(Map<String, dynamic> json) {
    return Programme(
      id: json['id'] as int?,
      titre: json['titre'] as String,
      description: json['description'] as String?,
      heureDebut: DateTime.parse(json['heureDebut'] as String),
      heureFin: DateTime.parse(json['heureFin'] as String),
      idFestival: json['idFestival'] as int,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is Programme &&
        other.id == id &&
        other.titre == titre &&
        other.description == description &&
        other.heureDebut == heureDebut &&
        other.heureFin == heureFin &&
        other.idFestival == idFestival;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      titre,
      description,
      heureDebut,
      heureFin,
      idFestival,
    );
  }

  @override
  String toString() {
    return 'Programme(id: $id, titre: $titre, idFestival: $idFestival, heureDebut: $heureDebut, heureFin: $heureFin)';
  }
}
