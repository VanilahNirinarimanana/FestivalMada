import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:festivalmada/features/authentification/services/etat_authentification.dart';
import 'package:festivalmada/features/profil/controllers/controleur_profil.dart';
import 'package:festivalmada/shared/widgets/etat_erreur.dart';
import 'package:festivalmada/features/profil/widgets/photo_profil.dart';
import 'package:festivalmada/shared/utils/gestion_erreurs.dart';
import 'package:festivalmada/shared/utils/messages_flottants.dart';
import 'package:festivalmada/shared/widgets/indicateur_chargement.dart';

class ModifierProfilView extends StatefulWidget {
  const ModifierProfilView({
    super.key,
    required this.etatAuthentification,
  });

  final EtatAuthentification etatAuthentification;

  @override
  State<ModifierProfilView> createState() => _ModifierProfilViewState();
}

class _ModifierProfilViewState extends State<ModifierProfilView> {
  final ControleurProfil _controleurProfil = ControleurProfil();
  final _cleFormulaire = GlobalKey<FormState>();

  late final TextEditingController _controleurNom;
  late final TextEditingController _controleurPrenom;
  late final TextEditingController _controleurEmail;
  late final TextEditingController _controleurPhoto;

  bool _chargement = true;
  bool _enregistrement = false;
  String? _messageErreur;

  @override
  void initState() {
    super.initState();
    final utilisateur = widget.etatAuthentification.utilisateur;
    _controleurNom = TextEditingController(text: utilisateur?.nom ?? '');
    _controleurPrenom = TextEditingController(text: utilisateur?.prenom ?? '');
    _controleurEmail = TextEditingController(text: utilisateur?.email ?? '');
    _controleurPhoto =
        TextEditingController(text: utilisateur?.photoProfil ?? '');
    _chargement = false;
  }

  @override
  void dispose() {
    _controleurNom.dispose();
    _controleurPrenom.dispose();
    _controleurEmail.dispose();
    _controleurPhoto.dispose();
    super.dispose();
  }

  Future<void> _enregistrer() async {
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
      var utilisateur = await _controleurProfil.mettreAJourProfil(
        idUtilisateur: idUtilisateur,
        idUtilisateurCourant: idUtilisateur,
        nom: _controleurNom.text,
        prenom: _controleurPrenom.text,
        email: _controleurEmail.text,
      );

      utilisateur = await _controleurProfil.mettreAJourPhotoProfil(
        idUtilisateur: idUtilisateur,
        idUtilisateurCourant: idUtilisateur,
        photoProfil: _controleurPhoto.text,
      );

      widget.etatAuthentification.definirUtilisateurConnecte(utilisateur);

      if (!mounted) {
        return;
      }

      MessagesFlottants.afficherSucces(context, 'Profil mis à jour avec succès.');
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
    final utilisateur = widget.etatAuthentification.utilisateur;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Modifier le profil'),
      ),
      body: _messageErreur != null
          ? EtatErreur(
              message: _messageErreur!,
              onReessayer: () => setState(() => _messageErreur = null),
            )
          : _chargement || utilisateur == null
              ? const IndicateurChargement()
              : Form(
                  key: _cleFormulaire,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                    children: [
                      Center(
                        child: PhotoProfil(
                          utilisateur: utilisateur.copyWith(
                            photoProfil: _controleurPhoto.text.trim().isEmpty
                                ? null
                                : _controleurPhoto.text.trim(),
                          ),
                          rayon: 48,
                        ),
                      ),
                      const SizedBox(height: 24),
                      TextFormField(
                        controller: _controleurPrenom,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Prénom',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                        validator: (valeur) {
                          if (valeur == null || valeur.trim().isEmpty) {
                            return 'Le prénom est obligatoire.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _controleurNom,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Nom',
                          prefixIcon: Icon(Icons.badge_outlined),
                        ),
                        validator: (valeur) {
                          if (valeur == null || valeur.trim().isEmpty) {
                            return 'Le nom est obligatoire.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _controleurEmail,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Email',
                          prefixIcon: Icon(Icons.email_outlined),
                        ),
                        validator: (valeur) {
                          if (valeur == null || valeur.trim().isEmpty) {
                            return 'L\'email est obligatoire.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _controleurPhoto,
                        textInputAction: TextInputAction.done,
                        decoration: const InputDecoration(
                          labelText: 'URL de la photo (optionnel)',
                          prefixIcon: Icon(Icons.image_outlined),
                        ),
                      ),
                      const SizedBox(height: 28),
                      FilledButton(
                        onPressed: _enregistrement ? null : _enregistrer,
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: _enregistrement
                            ? const IndicateurChargement.compact()
                            : const Text('Enregistrer les modifications'),
                      ),
                    ],
                  ),
                ),
    );
  }
}
