import 'package:flutter/foundation.dart';

import 'package:festivalmada/features/notifications/controllers/controleur_notification.dart';
import 'package:festivalmada/features/notifications/services/notificateur_notifications.dart';
import 'package:festivalmada/shared/models/notification_utilisateur.dart';

class EtatNotifications extends ChangeNotifier {
  EtatNotifications({
    ControleurNotification? controleurNotification,
    NotificateurNotifications? notificateur,
  })  : _controleurNotification =
            controleurNotification ?? ControleurNotification(),
        _notificateur = notificateur ?? NotificateurNotifications.instance {
    _notificateur.addListener(_surChangementNotifications);
  }

  final ControleurNotification _controleurNotification;
  final NotificateurNotifications _notificateur;

  int? _idUtilisateur;
  List<NotificationUtilisateur> _notifications = [];
  int _nombreNonLues = 0;
  bool _initialise = false;

  List<NotificationUtilisateur> get notifications =>
      List.unmodifiable(_notifications);
  int get nombreNonLues => _nombreNonLues;
  bool get initialise => _initialise;

  Future<void> initialiser(int idUtilisateur) async {
    _idUtilisateur = idUtilisateur;
    await rafraichir();
    _initialise = true;
    notifyListeners();
  }

  Future<void> rafraichir() async {
    final idUtilisateur = _idUtilisateur;
    if (idUtilisateur == null) {
      return;
    }

    _notifications =
        await _controleurNotification.obtenirParUtilisateur(idUtilisateur);
    _nombreNonLues =
        await _controleurNotification.compterNonLues(idUtilisateur);
    notifyListeners();
  }

  Future<void> marquerCommeLu(int id) async {
    final idUtilisateur = _idUtilisateur;
    if (idUtilisateur == null) {
      return;
    }

    await _controleurNotification.marquerCommeLu(
      id: id,
      idUtilisateur: idUtilisateur,
    );
    await rafraichir();
  }

  Future<void> marquerToutesCommeLues() async {
    final idUtilisateur = _idUtilisateur;
    if (idUtilisateur == null) {
      return;
    }

    await _controleurNotification.marquerToutesCommeLues(
      idUtilisateur: idUtilisateur,
    );
    await rafraichir();
  }

  Future<void> supprimer(int id) async {
    final idUtilisateur = _idUtilisateur;
    if (idUtilisateur == null) {
      return;
    }

    await _controleurNotification.supprimer(
      id: id,
      idUtilisateur: idUtilisateur,
    );
    await rafraichir();
  }

  void reinitialiser() {
    _idUtilisateur = null;
    _notifications = [];
    _nombreNonLues = 0;
    _initialise = false;
    notifyListeners();
  }

  void _surChangementNotifications() {
    rafraichir();
  }

  @override
  void dispose() {
    _notificateur.removeListener(_surChangementNotifications);
    super.dispose();
  }
}
