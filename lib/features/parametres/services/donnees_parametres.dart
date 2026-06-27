class DonneesParametres {
  const DonneesParametres({
    required this.modeSombre,
    required this.langue,
    required this.notificationsActives,
  });

  static const DonneesParametres valeursParDefaut = DonneesParametres(
    modeSombre: false,
    langue: LangueApplication.francais,
    notificationsActives: true,
  );

  final bool modeSombre;
  final String langue;
  final bool notificationsActives;

  DonneesParametres copyWith({
    bool? modeSombre,
    String? langue,
    bool? notificationsActives,
  }) {
    return DonneesParametres(
      modeSombre: modeSombre ?? this.modeSombre,
      langue: langue ?? this.langue,
      notificationsActives: notificationsActives ?? this.notificationsActives,
    );
  }
}

class LangueApplication {
  LangueApplication._();

  static const String francais = 'fr';
  static const String anglais = 'en';

  static const List<String> languesDisponibles = [francais, anglais];

  static const Map<String, String> libelles = {
    francais: 'Français',
    anglais: 'English',
  };

  static String libellePour(String code) {
    return libelles[code] ?? libelles[francais]!;
  }
}
