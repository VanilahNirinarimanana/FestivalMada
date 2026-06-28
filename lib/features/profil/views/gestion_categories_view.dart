import 'package:flutter/material.dart';

import 'package:festivalmada/features/festivals/controllers/controleur_categorie.dart';
import 'package:festivalmada/shared/utils/gestion_erreurs.dart';
import 'package:festivalmada/shared/widgets/etat_erreur.dart';
import 'package:festivalmada/shared/models/categorie.dart';
import 'package:festivalmada/shared/widgets/etat_vide.dart';
import 'package:festivalmada/shared/widgets/indicateur_chargement.dart';

class GestionCategoriesView extends StatefulWidget {
  const GestionCategoriesView({super.key});

  @override
  State<GestionCategoriesView> createState() => _GestionCategoriesViewState();
}

class _GestionCategoriesViewState extends State<GestionCategoriesView> {
  final ControleurCategorie _controleurCategorie = ControleurCategorie();

  bool _chargement = true;
  String? _messageErreur;
  List<Categorie> _categories = [];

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
      final categories = await _controleurCategorie.obtenirTous();
      if (!mounted) {
        return;
      }
      setState(() => _categories = categories);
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
        title: const Text('Catégories'),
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

    if (_categories.isEmpty) {
      return RefreshIndicator(
        onRefresh: _chargerDonnees,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            EtatVideListe(
              titre: 'Aucune catégorie',
              message: 'Aucune catégorie enregistrée pour le moment.',
              icone: Icons.category_outlined,
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _chargerDonnees,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _categories.length,
        separatorBuilder: (context, index) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final categorie = _categories[index];
          return Card(
            child: ListTile(
              leading: const Icon(Icons.category_outlined),
              title: Text(
                categorie.nom,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: categorie.description?.trim().isNotEmpty == true
                  ? Text(
                      categorie.description!.trim(),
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
