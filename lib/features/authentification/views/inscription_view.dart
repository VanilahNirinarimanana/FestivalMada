import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:festivalmada/features/authentification/services/etat_authentification.dart';
import 'package:festivalmada/features/authentification/widgets/carte_formulaire_auth.dart';
import 'package:festivalmada/shared/config/application_routes.dart';
import 'package:festivalmada/shared/utils/enumerations.dart';

class InscriptionView extends StatefulWidget {
  const InscriptionView({
    super.key,
    required this.etatAuthentification,
  });

  final EtatAuthentification etatAuthentification;

  @override
  State<InscriptionView> createState() => _InscriptionViewState();
}

class _InscriptionViewState extends State<InscriptionView> {
  final _cleFormulaire = GlobalKey<FormState>();
  final _controleurNom = TextEditingController();
  final _controleurPrenom = TextEditingController();
  final _controleurEmail = TextEditingController();
  final _controleurMotDePasse = TextEditingController();
  final _controleurConfirmation = TextEditingController();
  final _focusPrenom = FocusNode();
  final _focusEmail = FocusNode();
  final _focusMotDePasse = FocusNode();
  final _focusConfirmation = FocusNode();

  bool _motDePasseVisible = false;
  bool _confirmationVisible = false;
  bool _chargement = false;
  RoleUtilisateur _roleSelectionne = RoleUtilisateur.visiteur;

  @override
  void dispose() {
    _controleurNom.dispose();
    _controleurPrenom.dispose();
    _controleurEmail.dispose();
    _controleurMotDePasse.dispose();
    _controleurConfirmation.dispose();
    _focusPrenom.dispose();
    _focusEmail.dispose();
    _focusMotDePasse.dispose();
    _focusConfirmation.dispose();
    super.dispose();
  }

  Future<void> _sinscrire() async {
    if (!_cleFormulaire.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _chargement = true);

    try {
      final utilisateur =
          await widget.etatAuthentification.controleur.inscription(
        nom: _controleurNom.text,
        prenom: _controleurPrenom.text,
        email: _controleurEmail.text,
        motDePasse: _controleurMotDePasse.text,
        confirmationMotDePasse: _controleurConfirmation.text,
        role: _roleSelectionne,
      );
      widget.etatAuthentification.definirUtilisateurConnecte(utilisateur);
      if (!mounted) {
        return;
      }
      context.go(ApplicationRoutes.accueil);
    } on ArgumentError catch (erreur) {
      _afficherMessage(erreur.message ?? 'Inscription impossible.');
    } finally {
      if (mounted) {
        setState(() => _chargement = false);
      }
    }
  }

  void _afficherMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _chargement ? null : () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Inscription',
                    style: textTheme.headlineLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Rejoignez la communauté FestivalMada',
                    style: textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 32),
                  CarteFormulaireAuth(
                    enfant: Form(
                      key: _cleFormulaire,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextFormField(
                            controller: _controleurNom,
                            textInputAction: TextInputAction.next,
                            textCapitalization: TextCapitalization.words,
                            autovalidateMode:
                                AutovalidateMode.onUserInteraction,
                            onFieldSubmitted: (_) {
                              _focusPrenom.requestFocus();
                            },
                            decoration: const InputDecoration(
                              labelText: 'Nom',
                              prefixIcon: Icon(Icons.person_outline),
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
                            controller: _controleurPrenom,
                            focusNode: _focusPrenom,
                            textInputAction: TextInputAction.next,
                            textCapitalization: TextCapitalization.words,
                            autovalidateMode:
                                AutovalidateMode.onUserInteraction,
                            onFieldSubmitted: (_) {
                              _focusEmail.requestFocus();
                            },
                            decoration: const InputDecoration(
                              labelText: 'Prénom',
                              prefixIcon: Icon(Icons.badge_outlined),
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
                            controller: _controleurEmail,
                            focusNode: _focusEmail,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            autovalidateMode:
                                AutovalidateMode.onUserInteraction,
                            onFieldSubmitted: (_) {
                              _focusMotDePasse.requestFocus();
                            },
                            decoration: const InputDecoration(
                              labelText: 'Email',
                              hintText: 'exemple@email.com',
                              prefixIcon: Icon(Icons.email_outlined),
                            ),
                            validator: (valeur) {
                              if (valeur == null || valeur.trim().isEmpty) {
                                return 'L\'email est obligatoire.';
                              }
                              final formatEmail = RegExp(
                                r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
                              );
                              if (!formatEmail.hasMatch(valeur.trim())) {
                                return 'Le format de l\'email est invalide.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _controleurMotDePasse,
                            focusNode: _focusMotDePasse,
                            obscureText: !_motDePasseVisible,
                            textInputAction: TextInputAction.next,
                            autovalidateMode:
                                AutovalidateMode.onUserInteraction,
                            onFieldSubmitted: (_) {
                              _focusConfirmation.requestFocus();
                            },
                            decoration: InputDecoration(
                              labelText: 'Mot de passe',
                              prefixIcon: const Icon(Icons.lock_outline),
                              suffixIcon: IconButton(
                                onPressed: () {
                                  setState(() {
                                    _motDePasseVisible = !_motDePasseVisible;
                                  });
                                },
                                icon: Icon(
                                  _motDePasseVisible
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                ),
                              ),
                            ),
                            validator: (valeur) {
                              if (valeur == null || valeur.isEmpty) {
                                return 'Le mot de passe est obligatoire.';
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
                            focusNode: _focusConfirmation,
                            obscureText: !_confirmationVisible,
                            textInputAction: TextInputAction.done,
                            autovalidateMode:
                                AutovalidateMode.onUserInteraction,
                            onFieldSubmitted: (_) => _sinscrire(),
                            decoration: InputDecoration(
                              labelText: 'Confirmer le mot de passe',
                              prefixIcon: const Icon(Icons.lock_outline),
                              suffixIcon: IconButton(
                                onPressed: () {
                                  setState(() {
                                    _confirmationVisible =
                                        !_confirmationVisible;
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
                              if (valeur != _controleurMotDePasse.text) {
                                return 'Les mots de passe ne correspondent pas.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          DropdownButtonFormField<RoleUtilisateur>(
                            initialValue: _roleSelectionne,
                            decoration: const InputDecoration(
                              labelText: 'Rôle',
                              prefixIcon: Icon(Icons.work_outline),
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: RoleUtilisateur.visiteur,
                                child: Text('Visiteur'),
                              ),
                              DropdownMenuItem(
                                value: RoleUtilisateur.organisateur,
                                child: Text('Organisateur'),
                              ),
                            ],
                            onChanged: _chargement
                                ? null
                                : (role) {
                                    if (role != null) {
                                      setState(() {
                                        _roleSelectionne = role;
                                      });
                                    }
                                  },
                          ),
                          const SizedBox(height: 24),
                          FilledButton(
                            onPressed: _chargement ? null : _sinscrire,
                            style: FilledButton.styleFrom(
                              minimumSize: const Size.fromHeight(52),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: _chargement
                                ? const SizedBox(
                                    height: 22,
                                    width: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text('S\'inscrire'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: _chargement ? null : () => context.pop(),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text('J\'ai déjà un compte'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
