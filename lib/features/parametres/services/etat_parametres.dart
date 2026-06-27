import 'package:flutter/material.dart';

import 'package:festivalmada/features/parametres/controllers/controleur_parametres.dart';
import 'package:festivalmada/features/parametres/services/donnees_parametres.dart';

class EtatParametres extends ChangeNotifier {
  EtatParametres({ControleurParametres? controleurParametres})
      : _controleurParametres =
            controleurParametres ?? ControleurParametres();

  final ControleurParametres _controleurParametres;

  bool _initialise = false;
  DonneesParametres _parametres = DonneesParametres.valeursParDefaut;

  bool get initialise => _initialise;
  DonneesParametres get parametres => _parametres;
  ControleurParametres get controleur => _controleurParametres;

  bool get modeSombre => _parametres.modeSombre;
  String get langue => _parametres.langue;
  bool get notificationsActives => _parametres.notificationsActives;

  ThemeMode get themeMode =>
      _parametres.modeSombre ? ThemeMode.dark : ThemeMode.light;

  Locale get locale => Locale(_parametres.langue);

  Future<void> initialiser() async {
    _parametres = await _controleurParametres.chargerParametres();
    _initialise = true;
    notifyListeners();
  }

  Future<void> definirModeSombre(bool modeSombre) async {
    _parametres = await _controleurParametres.definirModeSombre(modeSombre);
    notifyListeners();
  }

  Future<void> definirLangue(String langue) async {
    _parametres = await _controleurParametres.definirLangue(langue);
    notifyListeners();
  }

  Future<void> definirNotificationsActives(bool actives) async {
    _parametres =
        await _controleurParametres.definirNotificationsActives(actives);
    notifyListeners();
  }

  Future<void> reinitialiserPreferences() async {
    _parametres = await _controleurParametres.reinitialiserPreferences();
    notifyListeners();
  }
}
