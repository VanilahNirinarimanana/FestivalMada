class UtilitairesProgramme {
  UtilitairesProgramme._();

  static String formaterDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  static String formaterHeure(DateTime date) {
    return '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
  }

  static String formaterPlageHoraire(DateTime debut, DateTime fin) {
    return '${formaterHeure(debut)} – ${formaterHeure(fin)}';
  }

  static String formaterPlageComplete(DateTime debut, DateTime fin) {
    if (_memeJour(debut, fin)) {
      return '${formaterDate(debut)} · ${formaterPlageHoraire(debut, fin)}';
    }
    return '${formaterDate(debut)} ${formaterHeure(debut)} – '
        '${formaterDate(fin)} ${formaterHeure(fin)}';
  }

  static String formaterDuree(DateTime debut, DateTime fin) {
    final duree = fin.difference(debut);
    final heures = duree.inHours;
    final minutes = duree.inMinutes.remainder(60);

    if (heures > 0 && minutes > 0) {
      return '${heures}h ${minutes.toString().padLeft(2, '0')}min';
    }
    if (heures > 0) {
      return '${heures}h';
    }
    return '${minutes}min';
  }

  static bool _memeJour(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
