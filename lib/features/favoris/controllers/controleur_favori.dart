import 'package:festivalmada/shared/models/favori.dart';
import 'package:festivalmada/features/favoris/services/service_favori.dart';

class ControleurFavori {
  ControleurFavori({ServiceFavori? serviceFavori})
      : _serviceFavori = serviceFavori ?? ServiceFavori();

  final ServiceFavori _serviceFavori;

  Future<Favori> ajouter(Favori favori) {
    return _serviceFavori.ajouter(favori);
  }

  Future<Favori> modifier(Favori favori) {
    return _serviceFavori.modifier(favori);
  }

  Future<void> supprimer(int id) {
    return _serviceFavori.supprimer(id);
  }

  Future<Favori?> obtenirParId(int id) {
    return _serviceFavori.obtenirParId(id);
  }

  Future<List<Favori>> obtenirTous() {
    return _serviceFavori.obtenirTous();
  }
}
