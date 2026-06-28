import 'package:flutter/material.dart';

import 'package:festivalmada/features/festivals/controllers/controleur_region.dart';
import 'package:festivalmada/shared/utils/gestion_erreurs.dart';
import 'package:festivalmada/shared/widgets/etat_erreur.dart';
import 'package:festivalmada/shared/models/region.dart';
import 'package:festivalmada/shared/widgets/etat_vide.dart';
import 'package:festivalmada/shared/widgets/indicateur_chargement.dart';

class GestionRegionsView extends StatefulWidget {
  const GestionRegionsView({super.key});

  @override
  State<GestionRegionsView> createState() => _GestionRegionsViewState();
}

class _GestionRegionsViewState extends State<GestionRegionsView> {
  final ControleurRegion _controleurRegion = ControleurRegion();

  bool _chargement = true;
  String? _messageErreur;
  List<Region> _regions = [];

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
      final regions = await _controleurRegion.obtenirTous();
      if (!mounted) {
        return;
      }
      setState(() => _regions = regions);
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Régions'),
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

    if (_regions.isEmpty) {
      return RefreshIndicator(
        onRefresh: _chargerDonnees,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            EtatVideListe(
              titre: 'Aucune région',
              message: 'Aucune région enregistrée pour le moment.',
              icone: Icons.map_outlined,
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _chargerDonnees,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _regions.length,
        separatorBuilder: (context, index) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final region = _regions[index];
          return Card(
            child: ListTile(
              leading: const Icon(Icons.map_outlined),
              title: Text(
                region.nom,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: region.description?.trim().isNotEmpty == true
                  ? Text(
                      region.description!.trim(),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    )
                  : null,
            ),
          );
        },
      ),
    );
  }
}
