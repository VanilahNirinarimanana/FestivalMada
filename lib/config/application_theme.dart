import 'package:flutter/material.dart';

import 'application_couleurs.dart';

class ApplicationTheme {
  ApplicationTheme._();

  static ThemeData get themeClair {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: ApplicationCouleurs.principale,
        secondary: ApplicationCouleurs.secondaire,
      ),
      scaffoldBackgroundColor: ApplicationCouleurs.arrierePlan,
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        elevation: 0,
      ),
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          color: ApplicationCouleurs.texte,
          fontWeight: FontWeight.bold,
        ),
        bodyLarge: TextStyle(
          color: ApplicationCouleurs.texte,
        ),
        bodyMedium: TextStyle(
          color: ApplicationCouleurs.texteSecondaire,
        ),
      ),
    );
  }
}
