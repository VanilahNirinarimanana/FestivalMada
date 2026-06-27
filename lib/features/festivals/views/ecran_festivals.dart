import 'package:flutter/material.dart';

import 'package:festivalmada/features/festivals/controllers/controleur_categorie.dart';
import 'package:festivalmada/features/festivals/controllers/controleur_festival.dart';
import 'package:festivalmada/features/festivals/controllers/controleur_region.dart';
import 'package:festivalmada/shared/models/festival.dart';
import 'package:festivalmada/shared/widgets/carte_festival.dart';

class EcranFestivals extends StatefulWidget {
  const EcranFestivals({super.key});

  @override
  State<EcranFestivals> createState() => _EcranFestivalsState();
}

class _EcranFestivalsState extends State<EcranFestivals> {
  final ControleurFestival _controleurFestival = ControleurFestival();
  final ControleurCategorie _controleurCategorie = ControleurCategorie();
  final ControleurRegion _controleurRegion = ControleurRegion();

  bool _chargement = true;
  List<Festival> _festivals = [];
  Map<int, String> _nomsRegions = {};
  Map<int, String> _nomsCategories = {};

  @override
  void initState() {
    super.initState();
    _chargerDonnees();
  }

  Future<void> _chargerDonnees() async {
    try {
      final festivals = await _controleurFestival.obtenirTous();
      final categories = await _controleurCategorie.obtenirTous();
      final regions = await _controleurRegion.obtenirTous();

      if (!mounted) {
        return;
      }

      setState(() {
        _festivals = festivals;
        _nomsRegions = {
          for (final region in regions)
            if (region.id != null) region.id!: region.nom,
        };
        _nomsCategories = {
          for (final categorie in categories)
            if (categorie.id != null) categorie.id!: categorie.nom,
        };
      });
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
        title: const Text('Festivals'),
      ),
      body: _chargement
          ? const Center(child: CircularProgressIndicator())
          : _festivals.isEmpty
              ? const Center(child: Text('Aucun festival disponible'))
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: _festivals.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 16),
                  itemBuilder: (context, index) {
                    final festival = _festivals[index];
                    return CarteFestival(
                      festival: festival,
                      nomRegion: _nomsRegions[festival.idRegion] ?? '',
                      nomCategorie:
                          _nomsCategories[festival.idCategorie] ?? '',
                      onVoir: () {},
                    );
                  },
                ),
    );
  }
}
