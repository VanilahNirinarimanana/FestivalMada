import 'package:shared_preferences/shared_preferences.dart';

class ServiceSession {
  ServiceSession({SharedPreferences? preferences})
      : _preferences = preferences;

  static const String _cleUtilisateurId = 'utilisateur_id';

  SharedPreferences? _preferences;

  Future<SharedPreferences> get _preferencesInstance async {
    return _preferences ??= await SharedPreferences.getInstance();
  }

  Future<void> sauvegarderSession(int utilisateurId) async {
    final preferences = await _preferencesInstance;
    await preferences.setInt(_cleUtilisateurId, utilisateurId);
  }

  Future<void> effacerSession() async {
    final preferences = await _preferencesInstance;
    await preferences.remove(_cleUtilisateurId);
  }

  Future<int?> obtenirUtilisateurId() async {
    final preferences = await _preferencesInstance;
    return preferences.getInt(_cleUtilisateurId);
  }

  Future<bool> estConnecte() async {
    final utilisateurId = await obtenirUtilisateurId();
    return utilisateurId != null;
  }
}
