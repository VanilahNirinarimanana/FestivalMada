import 'package:festivalmada/features/notifications/services/service_notification.dart';
import 'package:festivalmada/shared/models/notification_utilisateur.dart';

class ControleurNotification {
  ControleurNotification({ServiceNotification? serviceNotification})
      : _serviceNotification = serviceNotification ?? ServiceNotification();

  final ServiceNotification _serviceNotification;

  Future<List<NotificationUtilisateur>> obtenirParUtilisateur(
    int idUtilisateur,
  ) {
    return _serviceNotification.obtenirParUtilisateur(idUtilisateur);
  }

  Future<int> compterNonLues(int idUtilisateur) {
    return _serviceNotification.compterNonLues(idUtilisateur);
  }

  Future<void> marquerCommeLu({
    required int id,
    required int idUtilisateur,
  }) {
    return _serviceNotification.marquerCommeLu(
      id: id,
      idUtilisateur: idUtilisateur,
    );
  }

  Future<void> marquerToutesCommeLues({required int idUtilisateur}) {
    return _serviceNotification.marquerToutesCommeLues(
      idUtilisateur: idUtilisateur,
    );
  }

  Future<void> supprimer({
    required int id,
    required int idUtilisateur,
  }) {
    return _serviceNotification.supprimer(
      id: id,
      idUtilisateur: idUtilisateur,
    );
  }
}
