import 'package:flutter/material.dart';

import 'package:festivalmada/features/notifications/widgets/carte_notification.dart';
import 'package:festivalmada/main.dart';
import 'package:festivalmada/shared/models/notification_utilisateur.dart';
import 'package:festivalmada/shared/utils/gestion_erreurs.dart';
import 'package:festivalmada/shared/utils/messages_flottants.dart';
import 'package:festivalmada/shared/widgets/etat_erreur.dart';
import 'package:festivalmada/shared/widgets/etat_vide.dart';
import 'package:festivalmada/shared/widgets/indicateur_chargement.dart';

class ListeNotificationsView extends StatefulWidget {
  const ListeNotificationsView({super.key});

  @override
  State<ListeNotificationsView> createState() => _ListeNotificationsViewState();
}

class _ListeNotificationsViewState extends State<ListeNotificationsView> {
  bool _chargement = true;
  String? _messageErreur;

  @override
  void initState() {
    super.initState();
    _chargerDonnees();
    etatNotificationsApplication.addListener(_surMiseAJour);
  }

  @override
  void dispose() {
    etatNotificationsApplication.removeListener(_surMiseAJour);
    super.dispose();
  }

  void _surMiseAJour() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _chargerDonnees() async {
    setState(() {
      _chargement = true;
      _messageErreur = null;
    });

    try {
      await etatNotificationsApplication.rafraichir();
    } catch (erreur) {
      if (mounted) {
        setState(
          () => _messageErreur = GestionErreurs.messageUtilisateur(erreur),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _chargement = false);
      }
    }
  }

  Future<void> _ouvrirNotification(int id) async {
    try {
      await etatNotificationsApplication.marquerCommeLu(id);
    } catch (erreur) {
      if (mounted) {
        MessagesFlottants.afficherErreur(
          context,
          GestionErreurs.messageUtilisateur(erreur),
        );
      }
    }
  }

  Future<void> _supprimerNotification(int id) async {
    try {
      await etatNotificationsApplication.supprimer(id);
      if (mounted) {
        MessagesFlottants.afficherSucces(context, 'Notification supprimée.');
      }
    } catch (erreur) {
      if (mounted) {
        MessagesFlottants.afficherErreur(
          context,
          GestionErreurs.messageUtilisateur(erreur),
        );
      }
    }
  }

  Future<void> _marquerToutesCommeLues() async {
    try {
      await etatNotificationsApplication.marquerToutesCommeLues();
      if (mounted) {
        MessagesFlottants.afficherSucces(
          context,
          'Toutes les notifications ont été marquées comme lues.',
        );
      }
    } catch (erreur) {
      if (mounted) {
        MessagesFlottants.afficherErreur(
          context,
          GestionErreurs.messageUtilisateur(erreur),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final notifications = etatNotificationsApplication.notifications;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (notifications.any((notification) => !notification.lu))
            TextButton(
              onPressed: _marquerToutesCommeLues,
              child: const Text('Tout lire'),
            ),
        ],
      ),
      body: _construireCorps(notifications),
    );
  }

  Widget _construireCorps(List<NotificationUtilisateur> notifications) {
    if (_chargement && notifications.isEmpty) {
      return const IndicateurChargement();
    }

    if (_messageErreur != null) {
      return EtatErreur(
        message: _messageErreur!,
        onReessayer: _chargerDonnees,
      );
    }

    if (notifications.isEmpty) {
      return RefreshIndicator(
        onRefresh: _chargerDonnees,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            EtatVideListe(
              titre: 'Aucune notification',
              message: 'Vous serez informé ici des événements importants.',
              icone: Icons.notifications_none_outlined,
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _chargerDonnees,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: notifications.length,
        separatorBuilder: (context, index) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final notification = notifications[index];
          return CarteNotification(
            notification: notification,
            onAppuyer: () => _ouvrirNotification(notification.id!),
            onSupprimer: () => _supprimerNotification(notification.id!),
          );
        },
      ),
    );
  }
}
