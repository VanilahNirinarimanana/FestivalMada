import 'package:flutter/material.dart';

import 'package:festivalmada/features/festivals/widgets/utilitaires_festival.dart';
import 'package:festivalmada/features/profil/controllers/controleur_profil.dart';
import 'package:festivalmada/features/profil/widgets/etat_erreur_profil.dart';
import 'package:festivalmada/shared/models/festival.dart';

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
      final festivals = await _controleurProfil.listerFestivalsEnAttente();
      if (!mounted) {
        return;
      }
      setState(() => _festivals = festivals);
    } catch (erreur) {
      if (!mounted) {
        return;
      }
      setState(() => _messageErreur = erreur.toString());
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
      await _controleurProfil.validerFestival(festival.id!);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('« ${festival.nom} » validé.')),
        );
        await _chargerDonnees();
      }
    } on ArgumentError catch (erreur) {
      _afficherMessage(erreur.message ?? 'Action impossible.');
    }
  }

  Future<void> _refuser(Festival festival) async {
    if (festival.id == null) {
      return;
    }

    final confirmer = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Refuser le festival'),
          content: Text(
            'Voulez-vous refuser « ${festival.nom} » ?',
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

    if (confirmer != true || !mounted) {
      return;
    }

    try {
      await _controleurProfil.refuserFestival(festival.id!);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('« ${festival.nom} » refusé.')),
        );
        await _chargerDonnees();
      }
    } on ArgumentError catch (erreur) {
      _afficherMessage(erreur.message ?? 'Action impossible.');
    }
  }

  void _afficherMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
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
      return const Center(child: CircularProgressIndicator());
    }

    if (_messageErreur != null) {
      return EtatErreurProfil(
        message: _messageErreur!,
        onReessayer: _chargerDonnees,
      );
    }

    if (_festivals.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text(
            'Aucun festival en attente de validation.',
            textAlign: TextAlign.center,
          ),
        ),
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
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${festival.lieu} · ${UtilitairesFestival.formaterPeriode(festival.dateDebut, festival.dateFin)}',
                    style: Theme.of(context).textTheme.bodySmall,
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
