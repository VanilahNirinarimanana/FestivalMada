import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

class SelecteurImage {
  SelecteurImage._();

  static final ImagePicker _selecteur = ImagePicker();

  static Future<String?> selectionnerDepuisGalerie(BuildContext context) async {
    final permissionAccordee = await _demanderPermissionGalerie();
    if (!permissionAccordee) {
      if (context.mounted) {
        throw ArgumentError(
          'Permission refusée pour accéder à la galerie photos.',
        );
      }
      return null;
    }

    final image = await _selecteur.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1920,
      maxHeight: 1920,
      imageQuality: 85,
    );

    return image?.path;
  }

  static Future<bool> _demanderPermissionGalerie() async {
    if (!Platform.isAndroid && !Platform.isIOS) {
      return true;
    }

    if (Platform.isAndroid) {
      var statut = await Permission.photos.status;
      if (statut.isDenied || statut.isRestricted) {
        statut = await Permission.photos.request();
      }
      if (statut.isGranted || statut.isLimited) {
        return true;
      }

      statut = await Permission.storage.status;
      if (statut.isDenied || statut.isRestricted) {
        statut = await Permission.storage.request();
      }
      return statut.isGranted;
    }

    var statut = await Permission.photos.status;
    if (statut.isDenied || statut.isRestricted) {
      statut = await Permission.photos.request();
    }
    return statut.isGranted || statut.isLimited;
  }
}
