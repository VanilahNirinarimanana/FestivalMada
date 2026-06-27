import 'package:festivalmada/shared/utils/enumerations.dart';

class UtilitairesFestival {
  UtilitairesFestival._();

  static String libelleStatut(StatutFestival statut) {
    switch (statut) {
      case StatutFestival.enAttente:
        return 'En attente';
      case StatutFestival.valide:
        return 'Validé';
      case StatutFestival.refuse:
        return 'Refusé';
    }
  }

  static String formaterDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  static String formaterPeriode(DateTime debut, DateTime fin) {
    return '${formaterDate(debut)} – ${formaterDate(fin)}';
  }
}
