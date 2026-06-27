import 'package:festivalmada/features/parametres/repositories/depot_parametres.dart';
import 'package:festivalmada/features/parametres/services/donnees_parametres.dart';

class ServiceParametres {
  ServiceParametres({DepotParametres? depotParametres})
      : _depotParametres = depotParametres ?? DepotParametres();

  static const String versionApplication = '1.0.0';

  static const String texteAPropos =
      'FestivalMada est une application mobile dédiée à la promotion '
      'des festivals culturels malgaches. Découvrez, explorez et '
      'partagez les événements qui célèbrent la richesse culturelle '
      'de Madagascar.';

  static const String textePolitiqueConfidentialite =
      'FestivalMada collecte uniquement les données nécessaires au '
      'fonctionnement de l\'application : informations de compte, '
      'préférences et favoris. Vos données sont stockées localement '
      'sur votre appareil et ne sont pas partagées avec des tiers '
      'sans votre consentement. Vous pouvez supprimer votre compte '
      'et vos données à tout moment depuis votre profil.';

  final DepotParametres _depotParametres;

  Future<DonneesParametres> chargerParametres() {
    return _depotParametres.charger();
  }

  Future<DonneesParametres> definirModeSombre(bool modeSombre) async {
    await _depotParametres.sauvegarderModeSombre(modeSombre);
    return (await _depotParametres.charger()).copyWith(modeSombre: modeSombre);
  }

  Future<DonneesParametres> definirLangue(String langue) async {
    if (!LangueApplication.languesDisponibles.contains(langue)) {
      throw ArgumentError('Langue non prise en charge : $langue');
    }

    await _depotParametres.sauvegarderLangue(langue);
    return (await _depotParametres.charger()).copyWith(langue: langue);
  }

  Future<DonneesParametres> definirNotificationsActives(bool actives) async {
    await _depotParametres.sauvegarderNotificationsActives(actives);
    return (await _depotParametres.charger())
        .copyWith(notificationsActives: actives);
  }

  Future<DonneesParametres> reinitialiserPreferences() async {
    await _depotParametres.reinitialiser();
    return DonneesParametres.valeursParDefaut;
  }
}
