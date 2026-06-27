import 'package:festivalmada/shared/utils/formatage_dates.dart';

class UtilitairesProgramme {
  UtilitairesProgramme._();

  static String formaterDate(DateTime date) => FormatageDates.formaterDate(date);

  static String formaterHeure(DateTime date) => FormatageDates.formaterHeure(date);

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
