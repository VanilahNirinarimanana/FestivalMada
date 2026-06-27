class Favori {
  const Favori({
    this.id,
    required this.idUtilisateur,
    required this.idFestival,
    required this.dateAjout,
  });

  final int? id;
  final int idUtilisateur;
  final int idFestival;
  final DateTime dateAjout;

  Favori copyWith({
    int? id,
    int? idUtilisateur,
    int? idFestival,
    DateTime? dateAjout,
  }) {
    return Favori(
      id: id ?? this.id,
      idUtilisateur: idUtilisateur ?? this.idUtilisateur,
      idFestival: idFestival ?? this.idFestival,
      dateAjout: dateAjout ?? this.dateAjout,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'id_utilisateur': idUtilisateur,
      'id_festival': idFestival,
      'date_ajout': dateAjout.toIso8601String(),
    };
  }

  factory Favori.fromMap(Map<String, dynamic> map) {
    return Favori(
      id: map['id'] as int?,
      idUtilisateur: map['id_utilisateur'] as int,
      idFestival: map['id_festival'] as int,
      dateAjout: DateTime.parse(map['date_ajout'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'idUtilisateur': idUtilisateur,
      'idFestival': idFestival,
      'dateAjout': dateAjout.toIso8601String(),
    };
  }

  factory Favori.fromJson(Map<String, dynamic> json) {
    return Favori(
      id: json['id'] as int?,
      idUtilisateur: json['idUtilisateur'] as int,
      idFestival: json['idFestival'] as int,
      dateAjout: DateTime.parse(json['dateAjout'] as String),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is Favori &&
        other.id == id &&
        other.idUtilisateur == idUtilisateur &&
        other.idFestival == idFestival &&
        other.dateAjout == dateAjout;
  }

  @override
  int get hashCode {
    return Object.hash(id, idUtilisateur, idFestival, dateAjout);
  }

  @override
  String toString() {
    return 'Favori(id: $id, idUtilisateur: $idUtilisateur, idFestival: $idFestival, dateAjout: $dateAjout)';
  }
}
