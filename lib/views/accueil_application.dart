import 'package:flutter/material.dart';

class AccueilApplication extends StatelessWidget {
  const AccueilApplication({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;

    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'FestivalMada',
              style: theme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Version 1.0',
              style: theme.bodyLarge,
            ),
            const SizedBox(height: 16),
            Text(
              'Projet initialisé avec succès',
              style: theme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
