import 'package:festivalmada/shared/models/festival.dart';

class FiltreCollection {
  FiltreCollection._();

  static List<Festival> filtrerFestivals({
    required List<Festival> source,
    String terme = '',
    int? idRegion,
    int? idCategorie,
  }) {
    var resultat = List<Festival>.from(source);

    final termeNormalise = terme.trim().toLowerCase();
    if (termeNormalise.isNotEmpty) {
      resultat = resultat.where((festival) {
        final nom = festival.nom.toLowerCase();
        final lieu = festival.lieu.toLowerCase();
        final description = festival.description?.toLowerCase() ?? '';
        return nom.contains(termeNormalise) ||
            lieu.contains(termeNormalise) ||
            description.contains(termeNormalise);
      }).toList();
    }

    if (idRegion != null) {
      resultat =
          resultat.where((festival) => festival.idRegion == idRegion).toList();
    }

    if (idCategorie != null) {
      resultat = resultat
          .where((festival) => festival.idCategorie == idCategorie)
          .toList();
    }

    return resultat;
  }

  static bool filtresActifs({
    String terme = '',
    int? idRegion,
    int? idCategorie,
  }) {
    return terme.trim().isNotEmpty ||
        idRegion != null ||
        idCategorie != null;
  }
}
