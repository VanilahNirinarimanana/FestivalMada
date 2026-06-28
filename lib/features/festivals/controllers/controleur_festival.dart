import 'package:festivalmada/shared/models/festival.dart';
import 'package:festivalmada/features/festivals/services/service_festival.dart';

class ControleurFestival {
  ControleurFestival({ServiceFestival? serviceFestival})
      : _serviceFestival = serviceFestival ?? ServiceFestival();

  final ServiceFestival _serviceFestival;

  Future<Festival> ajouter(Festival festival, int idUtilisateurCourant) {
    return _serviceFestival.ajouter(festival, idUtilisateurCourant);
  }

  Future<Festival> modifier(Festival festival, int idUtilisateurCourant) {
    return _serviceFestival.modifier(festival, idUtilisateurCourant);
  }

  Future<void> supprimer(int id, int idUtilisateurCourant) {
    return _serviceFestival.supprimer(id, idUtilisateurCourant);
  }

  Future<Festival?> obtenirParId(int id) {
    return _serviceFestival.obtenirParId(id);
  }

  Future<List<Festival>> obtenirTous() {
    return _serviceFestival.obtenirTous();
  }

  Future<List<Festival>> obtenirFestivalsValides() {
    return _serviceFestival.obtenirFestivalsValides();
  }

  Future<List<Festival>> obtenirFestivalsCatalogue({
    int? idUtilisateurCourant,
  }) {
    return _serviceFestival.obtenirFestivalsCatalogue(
      idUtilisateurCourant: idUtilisateurCourant,
    );
  }

  Future<List<Festival>> rechercher({
    String? terme,
    int? idRegion,
    int? idCategorie,
  }) {
    return _serviceFestival.rechercher(
      terme: terme,
      idRegion: idRegion,
      idCategorie: idCategorie,
    );
  }
}
