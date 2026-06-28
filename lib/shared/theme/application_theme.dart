import 'package:flutter/material.dart';

import 'package:festivalmada/shared/constantes/dimensions_application.dart';
import 'package:festivalmada/shared/theme/application_couleurs.dart';

class ApplicationTheme {
  ApplicationTheme._();

  static ThemeData get themeClair => _construireTheme(Brightness.light);

  static ThemeData get themeSombre => _construireTheme(Brightness.dark);

  static ColorScheme _schemaCouleurs(Brightness luminosite) {
    final estClair = luminosite == Brightness.light;

    return ColorScheme(
      brightness: luminosite,
      primary: ApplicationCouleurs.principale,
      onPrimary: ApplicationCouleurs.surPrimaire,
      primaryContainer: estClair
          ? const Color(0xFFC8E6C9)
          : const Color(0xFF2E4A30),
      onPrimaryContainer: estClair
          ? const Color(0xFF0D3B12)
          : const Color(0xFFC8E6C9),
      secondary: ApplicationCouleurs.secondaire,
      onSecondary: ApplicationCouleurs.surSecondaire,
      secondaryContainer: estClair
          ? const Color(0xFFFFCDD2)
          : const Color(0xFF5C2020),
      onSecondaryContainer: estClair
          ? const Color(0xFF5C1010)
          : const Color(0xFFFFCDD2),
      tertiary: ApplicationCouleurs.accent,
      onTertiary: const Color(0xFF3E2723),
      tertiaryContainer: estClair
          ? const Color(0xFFFFECB3)
          : const Color(0xFF5C4A10),
      onTertiaryContainer: estClair
          ? const Color(0xFF3E2723)
          : const Color(0xFFFFECB3),
      error: ApplicationCouleurs.erreur,
      onError: ApplicationCouleurs.surPrimaire,
      errorContainer: estClair
          ? const Color(0xFFFFEBEE)
          : const Color(0xFF5C1A1A),
      onErrorContainer: estClair
          ? const Color(0xFF5C1010)
          : const Color(0xFFFFCDD2),
      surface: estClair ? ApplicationCouleurs.carte : ApplicationCouleurs.carteSombre,
      onSurface: estClair ? ApplicationCouleurs.texte : const Color(0xFFE8E8E8),
      onSurfaceVariant: estClair
          ? ApplicationCouleurs.texteSecondaire
          : const Color(0xFFB0B0B0),
      outline: estClair ? const Color(0xFFBDBDBD) : const Color(0xFF5C5C5C),
      outlineVariant: estClair ? const Color(0xFFE0E0E0) : const Color(0xFF3A3A3A),
      shadow: Colors.black,
      scrim: Colors.black,
      inverseSurface: estClair ? const Color(0xFF303030) : const Color(0xFFE8E8E8),
      onInverseSurface: estClair ? const Color(0xFFF5F5F5) : const Color(0xFF303030),
      inversePrimary: estClair
          ? const Color(0xFF81C784)
          : ApplicationCouleurs.principale,
      surfaceTint: ApplicationCouleurs.principale,
      surfaceContainerHighest: estClair
          ? const Color(0xFFEEEEEE)
          : const Color(0xFF2C2C2C),
    );
  }

  static ThemeData _construireTheme(Brightness luminosite) {
    final estClair = luminosite == Brightness.light;
    final colorScheme = _schemaCouleurs(luminosite);

    return ThemeData(
      useMaterial3: true,
      brightness: luminosite,
      colorScheme: colorScheme,
      scaffoldBackgroundColor:
          estClair ? ApplicationCouleurs.arrierePlan : ApplicationCouleurs.arrierePlanSombre,
      cardTheme: CardThemeData(
        elevation: 0,
        color: estClair ? ApplicationCouleurs.carte : ApplicationCouleurs.carteSombre,
        margin: const EdgeInsets.all(DimensionsApplication.margeCarte),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DimensionsApplication.rayonM),
        ),
      ),
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: estClair
            ? ApplicationCouleurs.arrierePlan
            : ApplicationCouleurs.arrierePlanSombre,
        foregroundColor: colorScheme.onSurface,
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
        filled: true,
        fillColor: estClair
            ? ApplicationCouleurs.carte
            : colorScheme.surfaceContainerHighest,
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
      dialogTheme: DialogThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DimensionsApplication.rayonM),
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
