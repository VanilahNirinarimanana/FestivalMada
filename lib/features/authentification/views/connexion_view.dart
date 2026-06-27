import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:festivalmada/features/authentification/services/etat_authentification.dart';
import 'package:festivalmada/features/authentification/widgets/carte_formulaire_auth.dart';
import 'package:festivalmada/shared/config/application_routes.dart';

class ConnexionView extends StatefulWidget {
  const ConnexionView({
    super.key,
    required this.etatAuthentification,
  });

  final EtatAuthentification etatAuthentification;

  @override
  State<ConnexionView> createState() => _ConnexionViewState();
}

class _ConnexionViewState extends State<ConnexionView> {
  final _cleFormulaire = GlobalKey<FormState>();
  final _controleurEmail = TextEditingController();
  final _controleurMotDePasse = TextEditingController();
  final _focusMotDePasse = FocusNode();

  bool _motDePasseVisible = false;
  bool _chargement = false;

  @override
  void dispose() {
    _controleurEmail.dispose();
    _controleurMotDePasse.dispose();
    _focusMotDePasse.dispose();
    super.dispose();
  }

  Future<void> _seConnecter() async {
    if (!_cleFormulaire.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _chargement = true);

    try {
      final utilisateur = await widget.etatAuthentification.controleur.connexion(
        email: _controleurEmail.text,
        motDePasse: _controleurMotDePasse.text,
      );
      widget.etatAuthentification.definirUtilisateurConnecte(utilisateur);
      if (!mounted) {
        return;
      }
      context.go(ApplicationRoutes.accueil);
    } on ArgumentError catch (erreur) {
      _afficherMessage(erreur.message ?? 'Connexion impossible.');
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
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Connexion',
                    style: textTheme.headlineLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Accédez à vos festivals favoris',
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
                            controller: _controleurEmail,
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
                            textInputAction: TextInputAction.done,
                            autovalidateMode:
                                AutovalidateMode.onUserInteraction,
                            onFieldSubmitted: (_) => _seConnecter(),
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
                              return null;
                            },
                          ),
                          const SizedBox(height: 8),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: () {
                                _afficherMessage(
                                  'Contactez l\'administrateur pour réinitialiser votre mot de passe.',
                                );
                              },
                              child: const Text('Mot de passe oublié ?'),
                            ),
                          ),
                          const SizedBox(height: 24),
                          FilledButton(
                            onPressed: _chargement ? null : _seConnecter,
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
                                : const Text('Se connecter'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: _chargement
                        ? null
                        : () => context.push(ApplicationRoutes.inscription),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text('Créer un compte'),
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
