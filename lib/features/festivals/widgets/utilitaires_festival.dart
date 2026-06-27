import 'package:festivalmada/shared/utils/formatage_dates.dart';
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

  static String formaterDate(DateTime date) => FormatageDates.formaterDate(date);

  static String formaterPeriode(DateTime debut, DateTime fin) =>
      FormatageDates.formaterPeriode(debut, fin);
}
