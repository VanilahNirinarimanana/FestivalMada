class Categorie {
  const Categorie({
    this.id,
    required this.nom,
    this.description,
  });

  static const Object _sentinelle = Object();

  final int? id;
  final String nom;
  final String? description;

  Categorie copyWith({
    int? id,
    String? nom,
    Object? description = _sentinelle,
  }) {
    return Categorie(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      description: description == _sentinelle
          ? this.description
          : description as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nom': nom,
      'description': description,
    };
  }

  factory Categorie.fromMap(Map<String, dynamic> map) {
    return Categorie(
      id: map['id'] as int?,
      nom: map['nom'] as String,
      description: map['description'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nom': nom,
      'description': description,
    };
  }

  factory Categorie.fromJson(Map<String, dynamic> json) {
    return Categorie(
      id: json['id'] as int?,
      nom: json['nom'] as String,
      description: json['description'] as String?,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is Categorie &&
        other.id == id &&
        other.nom == nom &&
        other.description == description;
  }

  @override
  int get hashCode => Object.hash(id, nom, description);

  @override
  String toString() {
    return 'Categorie(id: $id, nom: $nom, description: $description)';
  }
}
