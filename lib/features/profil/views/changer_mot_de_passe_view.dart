import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:festivalmada/features/authentification/services/etat_authentification.dart';
import 'package:festivalmada/features/profil/controllers/controleur_profil.dart';
import 'package:festivalmada/shared/utils/gestion_erreurs.dart';
import 'package:festivalmada/shared/utils/messages_flottants.dart';
import 'package:festivalmada/shared/widgets/indicateur_chargement.dart';

class ChangerMotDePasseView extends StatefulWidget {
  const ChangerMotDePasseView({
    super.key,
    required this.etatAuthentification,
  });

  final EtatAuthentification etatAuthentification;

  @override
  State<ChangerMotDePasseView> createState() => _ChangerMotDePasseViewState();
}

class _ChangerMotDePasseViewState extends State<ChangerMotDePasseView> {
  final ControleurProfil _controleurProfil = ControleurProfil();
  final _cleFormulaire = GlobalKey<FormState>();
  final _controleurActuel = TextEditingController();
  final _controleurNouveau = TextEditingController();
  final _controleurConfirmation = TextEditingController();

  bool _motDePasseActuelVisible = false;
  bool _nouveauVisible = false;
  bool _confirmationVisible = false;
  bool _enregistrement = false;

  @override
  void dispose() {
    _controleurActuel.dispose();
    _controleurNouveau.dispose();
    _controleurConfirmation.dispose();
    super.dispose();
  }

  Future<void> _changerMotDePasse() async {
    if (_enregistrement) {
      return;
    }

    if (!_cleFormulaire.currentState!.validate()) {
      return;
    }

    final idUtilisateur = widget.etatAuthentification.utilisateur?.id;
    if (idUtilisateur == null) {
      MessagesFlottants.afficherErreur(context, 'Utilisateur non connecté.');
      return;
    }

    setState(() => _enregistrement = true);

    try {
      final utilisateur = await _controleurProfil.changerMotDePasse(
        idUtilisateur: idUtilisateur,
        idUtilisateurCourant: idUtilisateur,
        motDePasseActuel: _controleurActuel.text,
        nouveauMotDePasse: _controleurNouveau.text,
        confirmationMotDePasse: _controleurConfirmation.text,
      );

      widget.etatAuthentification.definirUtilisateurConnecte(utilisateur);

      if (!mounted) {
        return;
      }

      MessagesFlottants.afficherSucces(context, 'Mot de passe modifié avec succès.');
      context.pop();
    } on Object catch (erreur) {
      MessagesFlottants.afficherErreur(
        context,
        GestionErreurs.messageUtilisateur(erreur),
      );
    } finally {
      if (mounted) {
        setState(() => _enregistrement = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Changer le mot de passe'),
      ),
      body: Form(
        key: _cleFormulaire,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            TextFormField(
              controller: _controleurActuel,
              obscureText: !_motDePasseActuelVisible,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: 'Mot de passe actuel',
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  onPressed: () {
                    setState(() {
                      _motDePasseActuelVisible = !_motDePasseActuelVisible;
                    });
                  },
                  icon: Icon(
                    _motDePasseActuelVisible
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                  ),
                ),
              ),
              validator: (valeur) {
                if (valeur == null || valeur.isEmpty) {
                  return 'Le mot de passe actuel est obligatoire.';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _controleurNouveau,
              obscureText: !_nouveauVisible,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: 'Nouveau mot de passe',
                prefixIcon: const Icon(Icons.lock_reset_outlined),
                suffixIcon: IconButton(
                  onPressed: () {
                    setState(() => _nouveauVisible = !_nouveauVisible);
                  },
                  icon: Icon(
                    _nouveauVisible
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                  ),
                ),
              ),
              validator: (valeur) {
                if (valeur == null || valeur.isEmpty) {
                  return 'Le nouveau mot de passe est obligatoire.';
                }
                if (valeur.length < 6) {
                  return 'Minimum 6 caractères.';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _controleurConfirmation,
              obscureText: !_confirmationVisible,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                labelText: 'Confirmer le mot de passe',
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  onPressed: () {
                    setState(() {
                      _confirmationVisible = !_confirmationVisible;
                    });
                  },
                  icon: Icon(
                    _confirmationVisible
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                  ),
                ),
              ),
              validator: (valeur) {
                if (valeur == null || valeur.isEmpty) {
                  return 'La confirmation est obligatoire.';
                }
                if (valeur != _controleurNouveau.text) {
                  return 'Les mots de passe ne correspondent pas.';
                }
                return null;
              },
            ),
            const SizedBox(height: 28),
            FilledButton(
              onPressed: _enregistrement ? null : _changerMotDePasse,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: _enregistrement
                  ? const IndicateurChargement.compact()
                  : const Text('Mettre à jour le mot de passe'),
            ),
          ],
        ),
      ),
    );
  }
}
