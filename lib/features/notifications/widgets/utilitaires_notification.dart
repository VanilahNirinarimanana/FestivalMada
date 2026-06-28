import 'package:flutter/material.dart';

import 'package:festivalmada/shared/utils/enumerations.dart';
import 'package:festivalmada/shared/utils/formatage_dates.dart';

class UtilitairesNotification {
  UtilitairesNotification._();

  static IconData iconePourType(TypeNotification type) {
    switch (type) {
      case TypeNotification.demandeOrganisateurSoumise:
      case TypeNotification.demandeOrganisateurApprouvee:
      case TypeNotification.demandeOrganisateurRefusee:
        return Icons.badge_outlined;
      case TypeNotification.festivalSoumis:
      case TypeNotification.festivalApprouve:
      case TypeNotification.festivalRefuse:
      case TypeNotification.festivalModifie:
      case TypeNotification.festivalSupprime:
        return Icons.celebration_outlined;
      case TypeNotification.programmeAjoute:
      case TypeNotification.programmeModifie:
      case TypeNotification.programmeSupprime:
        return Icons.schedule_outlined;
      case TypeNotification.compteSupprime:
        return Icons.person_off_outlined;
      case TypeNotification.motDePasseChange:
        return Icons.lock_outline;
      case TypeNotification.profilModifie:
        return Icons.person_outline;
    }
  }

  static String formaterDate(DateTime date) {
    return '${FormatageDates.formaterDate(date)} à ${FormatageDates.formaterHeure(date)}';
  }
}
