class ValidationChamps {
  ValidationChamps._();

  static final RegExp formatEmail = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  static String normaliserEmail(String email) {
    return email.trim().toLowerCase();
  }

  static String normaliserTexte(String valeur) {
    return valeur.trim();
  }

  static void verifierEmail(String email) {
    final normalise = normaliserEmail(email);
    if (normalise.isEmpty) {
      throw ArgumentError('L\'email est obligatoire.');
    }
    if (!formatEmail.hasMatch(normalise)) {
      throw ArgumentError('Le format de l\'email est invalide.');
    }
  }

  static void verifierTexteObligatoire(String valeur, String libelle) {
    if (normaliserTexte(valeur).isEmpty) {
      throw ArgumentError('$libelle est obligatoire.');
    }
  }

  static void verifierMotDePasse(String motDePasse) {
    if (motDePasse.trim().isEmpty) {
      throw ArgumentError('Le mot de passe est obligatoire.');
    }
    if (motDePasse.length < 8) {
      throw ArgumentError(
        'Le mot de passe doit contenir au moins 8 caractères.',
      );
    }
    if (!RegExp(r'[A-Za-z]').hasMatch(motDePasse)) {
      throw ArgumentError(
        'Le mot de passe doit contenir au moins une lettre.',
      );
    }
    if (!RegExp(r'\d').hasMatch(motDePasse)) {
      throw ArgumentError(
        'Le mot de passe doit contenir au moins un chiffre.',
      );
    }
  }

  static void verifierConfirmationMotDePasse(
    String motDePasse,
    String confirmation,
  ) {
    if (confirmation.trim().isEmpty) {
      throw ArgumentError('La confirmation du mot de passe est obligatoire.');
    }
    if (motDePasse != confirmation) {
      throw ArgumentError('Les mots de passe ne correspondent pas.');
    }
  }

  static String? validateurEmail(String? valeur) {
    if (valeur == null || valeur.trim().isEmpty) {
      return 'L\'email est obligatoire.';
    }
    if (!formatEmail.hasMatch(normaliserEmail(valeur))) {
      return 'Le format de l\'email est invalide.';
    }
    return null;
  }

  static String? validateurMotDePasse(String? valeur) {
    if (valeur == null || valeur.isEmpty) {
      return 'Le mot de passe est obligatoire.';
    }
    try {
      verifierMotDePasse(valeur);
    } on ArgumentError catch (erreur) {
      return erreur.message;
    }
    return null;
  }
}
