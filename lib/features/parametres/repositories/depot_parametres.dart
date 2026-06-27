import 'package:shared_preferences/shared_preferences.dart';

import 'package:festivalmada/features/parametres/services/donnees_parametres.dart';

class DepotParametres {
  DepotParametres({SharedPreferences? preferences})
      : _preferences = preferences;

  static const String _cleModeSombre = 'parametres_mode_sombre';
  static const String _cleLangue = 'parametres_langue';
  static const String _cleNotifications = 'parametres_notifications_actives';

  SharedPreferences? _preferences;

  Future<SharedPreferences> get _preferencesInstance async {
    return _preferences ??= await SharedPreferences.getInstance();
  }

  Future<DonneesParametres> charger() async {
    final preferences = await _preferencesInstance;

    return DonneesParametres(
      modeSombre: preferences.getBool(_cleModeSombre) ??
          DonneesParametres.valeursParDefaut.modeSombre,
      langue: preferences.getString(_cleLangue) ??
          DonneesParametres.valeursParDefaut.langue,
      notificationsActives: preferences.getBool(_cleNotifications) ??
          DonneesParametres.valeursParDefaut.notificationsActives,
    );
  }

  Future<void> sauvegarderModeSombre(bool modeSombre) async {
    final preferences = await _preferencesInstance;
    await preferences.setBool(_cleModeSombre, modeSombre);
  }

  Future<void> sauvegarderLangue(String langue) async {
    final preferences = await _preferencesInstance;
    await preferences.setString(_cleLangue, langue);
  }

  Future<void> sauvegarderNotificationsActives(bool actives) async {
    final preferences = await _preferencesInstance;
    await preferences.setBool(_cleNotifications, actives);
  }

  Future<void> reinitialiser() async {
    final preferences = await _preferencesInstance;
    await preferences.remove(_cleModeSombre);
    await preferences.remove(_cleLangue);
    await preferences.remove(_cleNotifications);
  }
}
