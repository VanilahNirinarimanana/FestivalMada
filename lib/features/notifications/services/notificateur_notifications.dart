import 'package:flutter/foundation.dart';

/// Signale aux écrans qu'une notification a été créée ou modifiée.
class NotificateurNotifications extends ChangeNotifier {
  NotificateurNotifications._();

  static final NotificateurNotifications instance = NotificateurNotifications._();

  void signalerChangement() {
    notifyListeners();
  }
}
