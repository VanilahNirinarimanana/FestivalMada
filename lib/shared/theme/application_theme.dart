import 'package:flutter/material.dart';

import 'package:festivalmada/shared/constantes/dimensions_application.dart';
import 'package:festivalmada/shared/theme/application_couleurs.dart';

class ApplicationTheme {
  ApplicationTheme._();

  static ThemeData get themeClair => _construireTheme(Brightness.light);

  static ThemeData get themeSombre => _construireTheme(Brightness.dark);

  static ThemeData _construireTheme(Brightness luminosite) {
    final estClair = luminosite == Brightness.light;

    return ThemeData(
      useMaterial3: true,
      brightness: luminosite,
      colorScheme: ColorScheme.fromSeed(
        seedColor: ApplicationCouleurs.principale,
        secondary: ApplicationCouleurs.secondaire,
        brightness: luminosite,
        error: ApplicationCouleurs.erreur,
      ),
      scaffoldBackgroundColor: estClair
          ? ApplicationCouleurs.arrierePlan
          : const Color(0xFF121212),
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: const EdgeInsets.all(DimensionsApplication.margeCarte),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DimensionsApplication.rayonM),
        ),
      ),
      navigationBarTheme: const NavigationBarThemeData(
        height: 72,
        labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
      ),
      listTileTheme: const ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(
          horizontal: DimensionsApplication.paddingEcran,
          vertical: 4,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, DimensionsApplication.hauteurBouton),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(DimensionsApplication.rayonS),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, DimensionsApplication.hauteurBouton),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(DimensionsApplication.rayonS),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(0, DimensionsApplication.hauteurBouton),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(DimensionsApplication.rayonS),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DimensionsApplication.rayonS),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: DimensionsApplication.paddingEcran,
          vertical: 14,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DimensionsApplication.rayonS),
        ),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        },
      ),
      splashFactory: InkRipple.splashFactory,
      textTheme: TextTheme(
        headlineMedium: TextStyle(
          color: estClair ? ApplicationCouleurs.texte : null,
          fontWeight: FontWeight.bold,
        ),
        titleMedium: TextStyle(
          color: estClair ? ApplicationCouleurs.texte : null,
          fontWeight: FontWeight.bold,
        ),
        bodyLarge: TextStyle(
          color: estClair ? ApplicationCouleurs.texte : null,
        ),
        bodyMedium: TextStyle(
          color: estClair ? ApplicationCouleurs.texteSecondaire : null,
        ),
      ),
    );
  }
}
