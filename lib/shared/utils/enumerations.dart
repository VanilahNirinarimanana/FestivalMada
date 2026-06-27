enum RoleUtilisateur {
  visiteur,
  organisateur,
  administrateur;

  String get valeur => name;

  static RoleUtilisateur depuisValeur(String valeur) {
    return RoleUtilisateur.values.firstWhere(
      (role) => role.name == valeur,
      orElse: () => throw ArgumentError('Rôle invalide : $valeur'),
    );
  }
}

enum StatutFestival {
  enAttente,
  valide,
  refuse;

  String get valeur => name;

  static StatutFestival depuisValeur(String valeur) {
    return StatutFestival.values.firstWhere(
      (statut) => statut.name == valeur,
      orElse: () => throw ArgumentError('Statut invalide : $valeur'),
    );
  }
}
