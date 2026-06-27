import 'package:flutter/material.dart';

import 'package:festivalmada/shared/theme/application_couleurs.dart';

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
      cardTheme: CardThemeData(
        elevation: 0,
        margin: const EdgeInsets.all(12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      navigationBarTheme: const NavigationBarThemeData(
        height: 72,
        labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
      ),
      listTileTheme: const ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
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

  static ThemeData get themeSombre {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: ApplicationCouleurs.principale,
        secondary: ApplicationCouleurs.secondaire,
        brightness: Brightness.dark,
      ),
      scaffoldBackgroundColor: const Color(0xFF121212),
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: const EdgeInsets.all(12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      navigationBarTheme: const NavigationBarThemeData(
        height: 72,
        labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
      ),
      listTileTheme: const ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      ),
    );
  }
}
