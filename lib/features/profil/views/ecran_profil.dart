import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:festivalmada/features/authentification/services/etat_authentification.dart';
import 'package:festivalmada/shared/config/application_routes.dart';

class EcranProfil extends StatelessWidget {
  const EcranProfil({
    super.key,
    required this.etatAuthentification,
  });

  final EtatAuthentification etatAuthentification;

  Future<void> _deconnecter(BuildContext context) async {
    await etatAuthentification.controleur.deconnexion();
    etatAuthentification.definirDeconnecte();
    if (context.mounted) {
      context.go(ApplicationRoutes.connexion);
    }
  }

  @override
  Widget build(BuildContext context) {
    final utilisateur = etatAuthentification.utilisateur;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),
      ),
      body: utilisateur == null
          ? const Center(child: Text('Aucun utilisateur connecté'))
          : Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            radius: 32,
                            backgroundColor:
                                theme.colorScheme.primaryContainer,
                            child: Icon(
                              Icons.person,
                              color: theme.colorScheme.onPrimaryContainer,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            '${utilisateur.prenom} ${utilisateur.nom}',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(utilisateur.email),
                          const SizedBox(height: 8),
                          Text('Rôle : ${utilisateur.role.valeur}'),
                        ],
                      ),
                    ),
                  ),
                  const Spacer(),
                  OutlinedButton.icon(
                    onPressed: () => _deconnecter(context),
                    icon: const Icon(Icons.logout),
                    label: const Text('Se déconnecter'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
