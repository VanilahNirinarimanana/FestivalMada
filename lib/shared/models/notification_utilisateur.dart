import 'package:festivalmada/shared/utils/enumerations.dart';

class NotificationUtilisateur {
  const NotificationUtilisateur({
    this.id,
    required this.idUtilisateur,
    required this.type,
    required this.titre,
    required this.message,
    required this.lu,
    required this.dateCreation,
    this.idReference,
  });

  final int? id;
  final int idUtilisateur;
  final TypeNotification type;
  final String titre;
  final String message;
  final bool lu;
  final DateTime dateCreation;
  final int? idReference;

  NotificationUtilisateur copyWith({
    int? id,
    int? idUtilisateur,
    TypeNotification? type,
    String? titre,
    String? message,
    bool? lu,
    DateTime? dateCreation,
    int? idReference,
  }) {
    return NotificationUtilisateur(
      id: id ?? this.id,
      idUtilisateur: idUtilisateur ?? this.idUtilisateur,
      type: type ?? this.type,
      titre: titre ?? this.titre,
      message: message ?? this.message,
      lu: lu ?? this.lu,
      dateCreation: dateCreation ?? this.dateCreation,
      idReference: idReference ?? this.idReference,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'id_utilisateur': idUtilisateur,
      'type': type.valeur,
      'titre': titre,
      'message': message,
      'lu': lu ? 1 : 0,
      'date_creation': dateCreation.toIso8601String(),
      'id_reference': idReference,
    };
  }

  factory NotificationUtilisateur.fromMap(Map<String, dynamic> map) {
    return NotificationUtilisateur(
      id: map['id'] as int?,
      idUtilisateur: map['id_utilisateur'] as int,
      type: TypeNotification.depuisValeur(map['type'] as String),
      titre: map['titre'] as String,
      message: map['message'] as String,
      lu: (map['lu'] as int) == 1,
      dateCreation: DateTime.parse(map['date_creation'] as String),
      idReference: map['id_reference'] as int?,
    );
  }
}
