import 'package:sqflite/sqflite.dart';

class GestionErreurs {
  GestionErreurs._();

  static String messageUtilisateur(Object erreur) {
    if (erreur is ArgumentError) {
      final message = erreur.message?.toString().trim() ?? '';
      if (message.isNotEmpty) {
        return message;
      }
      return 'Opération impossible.';
    }

    if (erreur is DatabaseException) {
      return _messageBaseDeDonnees(erreur);
    }

    if (erreur is StateError) {
      return 'Application non initialisée. Redémarrez l\'application.';
    }

    final texte = erreur.toString();
    if (texte.startsWith('Exception:')) {
      return texte.replaceFirst('Exception:', '').trim();
    }

    return 'Une erreur inattendue est survenue. Réessayez.';
  }

  static String _messageBaseDeDonnees(DatabaseException exception) {
    final message = exception.toString().toLowerCase();
    if (message.contains('unique')) {
      return 'Cette donnée existe déjà.';
    }
    if (message.contains('foreign key')) {
      if (message.contains('insert') || message.contains('update')) {
        return 'Données de référence invalides. Rechargez la page et réessayez.';
      }
      return 'Impossible de supprimer : des éléments liés existent encore.';
    }
    if (message.contains('not null') || message.contains('constraint')) {
      return 'Certaines informations obligatoires sont manquantes.';
    }
    return 'Erreur de base de données. Réessayez.';
  }

  static Future<T> executer<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on ArgumentError {
      rethrow;
    } on DatabaseException catch (erreur) {
      throw ArgumentError(_messageBaseDeDonnees(erreur));
    }
  }
}
