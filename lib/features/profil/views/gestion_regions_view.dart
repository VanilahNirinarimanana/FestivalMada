import 'package:flutter/material.dart';

import 'package:festivalmada/features/festivals/controllers/controleur_region.dart';
import 'package:festivalmada/features/profil/widgets/etat_erreur_profil.dart';
import 'package:festivalmada/shared/models/region.dart';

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
      setState(() => _messageErreur = erreur.toString());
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
      return const Center(child: CircularProgressIndicator());
    }

    if (_messageErreur != null) {
      return EtatErreurProfil(
        message: _messageErreur!,
        onReessayer: _chargerDonnees,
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
              title: Text(region.nom),
              subtitle: region.description?.trim().isNotEmpty == true
                  ? Text(region.description!.trim())
                  : null,
            ),
          );
        },
      ),
    );
  }
}
