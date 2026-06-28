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

enum StatutDemandeOrganisateur {
  enAttente,
  accepte,
  refuse;

  String get valeur => name;

  static StatutDemandeOrganisateur depuisValeur(String valeur) {
    return StatutDemandeOrganisateur.values.firstWhere(
      (statut) => statut.name == valeur,
      orElse: () =>
          throw ArgumentError('Statut de demande organisateur invalide : $valeur'),
    );
  }
}

enum TypeNotification {
  demandeOrganisateurSoumise,
  demandeOrganisateurApprouvee,
  demandeOrganisateurRefusee,
  festivalSoumis,
  festivalApprouve,
  festivalRefuse,
  festivalModifie,
  festivalSupprime,
  programmeAjoute,
  programmeModifie,
  programmeSupprime,
  compteSupprime,
  motDePasseChange,
  profilModifie;

  String get valeur => name;

  static TypeNotification depuisValeur(String valeur) {
    return TypeNotification.values.firstWhere(
      (type) => type.name == valeur,
      orElse: () => throw ArgumentError('Type de notification invalide : $valeur'),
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
