import 'package:festivalmada/features/parametres/services/donnees_parametres.dart';
import 'package:festivalmada/features/parametres/services/service_parametres.dart';

class ControleurParametres {
  ControleurParametres({ServiceParametres? serviceParametres})
      : _serviceParametres = serviceParametres ?? ServiceParametres();

  final ServiceParametres _serviceParametres;

  Future<DonneesParametres> chargerParametres() {
    return _serviceParametres.chargerParametres();
  }

  Future<DonneesParametres> definirModeSombre(bool modeSombre) {
    return _serviceParametres.definirModeSombre(modeSombre);
  }

  Future<DonneesParametres> definirLangue(String langue) {
    return _serviceParametres.definirLangue(langue);
  }

  Future<DonneesParametres> definirNotificationsActives(bool actives) {
    return _serviceParametres.definirNotificationsActives(actives);
  }

  Future<DonneesParametres> reinitialiserPreferences() {
    return _serviceParametres.reinitialiserPreferences();
  }

  String get versionApplication => ServiceParametres.versionApplication;

  String get texteAPropos => ServiceParametres.texteAPropos;

  String get textePolitiqueConfidentialite =>
      ServiceParametres.textePolitiqueConfidentialite;
}
