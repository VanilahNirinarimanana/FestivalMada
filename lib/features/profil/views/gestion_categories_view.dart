import 'package:flutter/material.dart';

import 'package:festivalmada/features/festivals/controllers/controleur_categorie.dart';
import 'package:festivalmada/features/profil/widgets/etat_erreur_profil.dart';
import 'package:festivalmada/shared/models/categorie.dart';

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
        title: const Text('Catégories'),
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
        itemCount: _categories.length,
        separatorBuilder: (context, index) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final categorie = _categories[index];
          return Card(
            child: ListTile(
              leading: const Icon(Icons.category_outlined),
              title: Text(categorie.nom),
              subtitle: categorie.description?.trim().isNotEmpty == true
                  ? Text(categorie.description!.trim())
                  : null,
            ),
          );
        },
      ),
    );
  }
}
