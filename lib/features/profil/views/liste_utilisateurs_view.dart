import 'package:flutter/material.dart';

import 'package:festivalmada/features/profil/controllers/controleur_profil.dart';
import 'package:festivalmada/features/profil/widgets/etat_erreur_profil.dart';
import 'package:festivalmada/features/profil/widgets/utilitaires_profil.dart';
import 'package:festivalmada/shared/models/utilisateur.dart';

class ListeUtilisateursView extends StatefulWidget {
  const ListeUtilisateursView({super.key});

  @override
  State<ListeUtilisateursView> createState() => _ListeUtilisateursViewState();
}

class _ListeUtilisateursViewState extends State<ListeUtilisateursView> {
  final ControleurProfil _controleurProfil = ControleurProfil();

  bool _chargement = true;
  String? _messageErreur;
  List<Utilisateur> _utilisateurs = [];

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
      final utilisateurs = await _controleurProfil.listerUtilisateurs();
      if (!mounted) {
        return;
      }
      setState(() => _utilisateurs = utilisateurs);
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
        title: const Text('Utilisateurs'),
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
        itemCount: _utilisateurs.length,
        separatorBuilder: (context, index) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final utilisateur = _utilisateurs[index];
          return Card(
            child: ListTile(
              leading: CircleAvatar(
                child: Text(
                  UtilitairesProfil.initiales(
                    utilisateur.prenom,
                    utilisateur.nom,
                  ),
                ),
              ),
              title: Text('${utilisateur.prenom} ${utilisateur.nom}'),
              subtitle: Text(utilisateur.email),
              trailing: Chip(
                label: Text(
                  UtilitairesProfil.libelleRole(utilisateur.role),
                ),
                visualDensity: VisualDensity.compact,
              ),
            ),
          );
        },
      ),
    );
  }
}
