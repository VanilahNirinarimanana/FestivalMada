import 'package:flutter/material.dart';

import 'package:festivalmada/shared/models/utilisateur.dart';
import 'package:festivalmada/features/profil/widgets/utilitaires_profil.dart';
import 'package:festivalmada/shared/widgets/affichage_image_locale.dart';

class PhotoProfil extends StatelessWidget {
  const PhotoProfil({
    super.key,
    required this.utilisateur,
    this.rayon = 40,
    this.onAppuyer,
  });

  final Utilisateur utilisateur;
  final double rayon;
  final VoidCallback? onAppuyer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final photo = utilisateur.photoProfil?.trim();

    Widget contenu;
    if (photo != null && photo.isNotEmpty) {
      contenu = ClipOval(
        child: AffichageImageLocale(
          chemin: photo,
          largeur: rayon * 2,
          hauteur: rayon * 2,
          fit: BoxFit.cover,
          repli: _AvatarInitiales(
            utilisateur: utilisateur,
            rayon: rayon,
            colorScheme: colorScheme,
            theme: theme,
          ),
        ),
      );
    } else {
      contenu = _AvatarInitiales(
        utilisateur: utilisateur,
        rayon: rayon,
        colorScheme: colorScheme,
        theme: theme,
      );
    }

    if (onAppuyer == null) {
      return contenu;
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        contenu,
        Positioned(
          right: 0,
          bottom: 0,
          child: Material(
            color: colorScheme.primary,
            shape: const CircleBorder(),
            child: InkWell(
              onTap: onAppuyer,
              customBorder: const CircleBorder(),
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Icon(
                  Icons.camera_alt_rounded,
                  size: rayon * 0.35,
                  color: colorScheme.onPrimary,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _AvatarInitiales extends StatelessWidget {
  const _AvatarInitiales({
    required this.utilisateur,
    required this.rayon,
    required this.colorScheme,
    required this.theme,
  });

  final Utilisateur utilisateur;
  final double rayon;
  final ColorScheme colorScheme;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: rayon,
      backgroundColor: colorScheme.primaryContainer,
      child: Text(
        UtilitairesProfil.initiales(utilisateur.prenom, utilisateur.nom),
        style: theme.textTheme.titleLarge?.copyWith(
          color: colorScheme.onPrimaryContainer,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
