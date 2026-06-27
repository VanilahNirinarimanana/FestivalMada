import 'package:flutter/foundation.dart';

/// Notifie les écrans favoris lors d'un ajout ou retrait.
class NotificateurFavoris extends ChangeNotifier {
  NotificateurFavoris._();

  static final NotificateurFavoris instance = NotificateurFavoris._();

  void signalerChangement() {
    notifyListeners();
  }
}
