import 'package:flutter/foundation.dart';

import 'package:festivalmada/features/authentification/controllers/controleur_authentification.dart';
import 'package:festivalmada/shared/models/utilisateur.dart';

class EtatAuthentification extends ChangeNotifier {
  EtatAuthentification({ControleurAuthentification? controleurAuthentification})
      : _controleurAuthentification =
            controleurAuthentification ?? ControleurAuthentification();

  final ControleurAuthentification _controleurAuthentification;

  bool _initialise = false;
  bool _connecte = false;
  Utilisateur? _utilisateur;

  bool get initialise => _initialise;
  bool get connecte => _connecte;
  Utilisateur? get utilisateur => _utilisateur;
  ControleurAuthentification get controleur => _controleurAuthentification;

  Future<void> initialiser() async {
    _utilisateur = await _controleurAuthentification.utilisateurConnecte();
    _connecte = _utilisateur != null;
    _initialise = true;
    notifyListeners();
  }

  void definirUtilisateurConnecte(Utilisateur utilisateur) {
    _utilisateur = utilisateur;
    _connecte = true;
    notifyListeners();
  }

  void definirDeconnecte() {
    _utilisateur = null;
    _connecte = false;
    notifyListeners();
  }
}
