import 'package:flutter/material.dart';

import 'package:festivalmada/features/festivals/widgets/utilitaires_festival.dart';
import 'package:festivalmada/features/profil/controllers/controleur_profil.dart';
import 'package:festivalmada/main.dart';
import 'package:festivalmada/shared/utils/gestion_erreurs.dart';
import 'package:festivalmada/shared/widgets/etat_erreur.dart';
import 'package:festivalmada/shared/models/festival.dart';
import 'package:festivalmada/shared/utils/messages_flottants.dart';
import 'package:festivalmada/shared/widgets/etat_vide.dart';
import 'package:festivalmada/shared/widgets/indicateur_chargement.dart';

class ValidationFestivalsView extends StatefulWidget {
  const ValidationFestivalsView({super.key});

  @override
  State<ValidationFestivalsView> createState() =>
      _ValidationFestivalsViewState();
}

class _ValidationFestivalsViewState extends State<ValidationFestivalsView> {
  final ControleurProfil _controleurProfil = ControleurProfil();

  bool _chargement = true;
  String? _messageErreur;
  List<Festival> _festivals = [];

  @override
  void initState() {
    super.initState();
    _chargerDonnees();
  }

  Future<void> _chargerDonnees() async {
    setState(() {
      _chargement = true;
      _messageErreur = null;
    });

    try {
      final festivals = await _controleurProfil.listerFestivalsEnAttente(
        idUtilisateurCourant:
            etatAuthentificationApplication.utilisateur!.id!,
      );
      if (!mounted) {
        return;
      }
      setState(() => _festivals = festivals);
    } catch (erreur) {
      if (!mounted) {
        return;
      }
      setState(
        () => _messageErreur = GestionErreurs.messageUtilisateur(erreur),
      );
    } finally {
      if (mounted) {
        setState(() => _chargement = false);
      }
    }
  }

  Future<void> _valider(Festival festival) async {
    if (festival.id == null) {
      return;
    }

    try {
      await _controleurProfil.validerFestival(
        idFestival: festival.id!,
        idUtilisateurCourant:
            etatAuthentificationApplication.utilisateur!.id!,
      );
      if (mounted) {
        MessagesFlottants.afficherSucces(
          context,
          '« ${festival.nom} » validé.',
        );
        await _chargerDonnees();
      }
    } on Object catch (erreur) {
      if (!mounted) {
        return;
      }
      MessagesFlottants.afficherErreur(
        context,
        GestionErreurs.messageUtilisateur(erreur),
      );
    }
  }

  Future<void> _refuser(Festival festival) async {
    if (festival.id == null) {
      return;
    }

    final controleurMotif = TextEditingController();
    final confirmer = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Refuser le festival'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Voulez-vous refuser « ${festival.nom} » ?'),
              const SizedBox(height: 16),
              TextField(
                controller: controleurMotif,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Motif de refus (optionnel)',
                  hintText: 'Expliquez la raison du refus...',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Annuler'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Refuser'),
            ),
          ],
        );
      },
    );

    final motifRefus = controleurMotif.text;
    controleurMotif.dispose();

    if (confirmer != true || !mounted) {
      return;
    }

    try {
      await _controleurProfil.refuserFestival(
        idFestival: festival.id!,
        idUtilisateurCourant:
            etatAuthentificationApplication.utilisateur!.id!,
        motifRefus: motifRefus,
      );
      if (mounted) {
        MessagesFlottants.afficherSucces(
          context,
          '« ${festival.nom} » refusé.',
        );
        await _chargerDonnees();
      }
    } on Object catch (erreur) {
      if (!mounted) {
        return;
      }
      MessagesFlottants.afficherErreur(
        context,
        GestionErreurs.messageUtilisateur(erreur),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Validation des festivals'),
      ),
      body: _construireCorps(),
    );
  }

  Widget _construireCorps() {
    if (_chargement) {
      return const IndicateurChargement();
    }

    if (_messageErreur != null) {
      return EtatErreur(
        message: _messageErreur!,
        onReessayer: _chargerDonnees,
      );
    }

    if (_festivals.isEmpty) {
      return const EtatVide(
        centrer: true,
        titre: 'Aucune validation en attente',
        message:
            'Tous les festivals soumis ont déjà été traités. Revenez plus tard.',
        icone: Icons.task_alt_outlined,
      );
    }

    return RefreshIndicator(
      onRefresh: _chargerDonnees,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _festivals.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final festival = _festivals[index];
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    festival.nom,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${festival.lieu} · ${UtilitairesFestival.formaterPeriode(festival.dateDebut, festival.dateFin)}',
                    style: Theme.of(context).textTheme.bodySmall,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => _refuser(festival),
                          child: const Text('Refuser'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          onPressed: () => _valider(festival),
                          child: const Text('Valider'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
