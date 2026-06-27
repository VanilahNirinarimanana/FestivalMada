import 'package:flutter/material.dart';

import 'package:festivalmada/features/favoris/controllers/controleur_favori.dart';
import 'package:festivalmada/features/festivals/controllers/controleur_festival.dart';
import 'package:festivalmada/shared/models/favori.dart';
import 'package:festivalmada/shared/models/festival.dart';

class EcranFavoris extends StatefulWidget {
  const EcranFavoris({super.key});

  @override
  State<EcranFavoris> createState() => _EcranFavorisState();
}

class _EcranFavorisState extends State<EcranFavoris> {
  final ControleurFavori _controleurFavori = ControleurFavori();
  final ControleurFestival _controleurFestival = ControleurFestival();

  bool _chargement = true;
  List<Favori> _favoris = [];
  Map<int, Festival> _festivals = {};

  @override
  void initState() {
    super.initState();
    _chargerDonnees();
  }

  Future<void> _chargerDonnees() async {
    try {
      final favoris = await _controleurFavori.obtenirTous();
      final festivals = await _controleurFestival.obtenirTous();

      if (!mounted) {
        return;
      }

      setState(() {
        _favoris = favoris;
        _festivals = {
          for (final festival in festivals)
            if (festival.id != null) festival.id!: festival,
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
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Favoris'),
      ),
      body: _chargement
          ? const Center(child: CircularProgressIndicator())
          : _favoris.isEmpty
              ? const Center(child: Text('Aucun favori enregistré'))
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: _favoris.length,
                  separatorBuilder: (context, index) =>
                      const Divider(height: 24),
                  itemBuilder: (context, index) {
                    final favori = _favoris[index];
                    final festival = _festivals[favori.idFestival];
                    final titre = festival?.nom ?? 'Festival #${favori.idFestival}';

                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor: theme.colorScheme.primaryContainer,
                        child: Icon(
                          Icons.favorite,
                          color: theme.colorScheme.onPrimaryContainer,
                        ),
                      ),
                      title: Text(titre),
                      subtitle: Text(
                        'Ajouté le ${favori.dateAjout.day.toString().padLeft(2, '0')}/'
                        '${favori.dateAjout.month.toString().padLeft(2, '0')}/'
                        '${favori.dateAjout.year}',
                      ),
                    );
                  },
                ),
    );
  }
}
