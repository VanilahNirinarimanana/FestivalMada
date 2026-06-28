import 'package:festivalmada/shared/models/categorie.dart';
import 'package:festivalmada/features/festivals/services/service_categorie.dart';

class ControleurCategorie {
  factory ControleurCategorie({ServiceCategorie? serviceCategorie}) {
    if (serviceCategorie != null) {
      return ControleurCategorie._(serviceCategorie);
    }
    return _instance;
  }

  ControleurCategorie._(this._serviceCategorie);

  static final ControleurCategorie _instance =
      ControleurCategorie._(ServiceCategorie());

  final ServiceCategorie _serviceCategorie;

  Future<Categorie> ajouter(
    Categorie categorie,
    int idUtilisateurCourant,
  ) {
    return _serviceCategorie.ajouter(categorie, idUtilisateurCourant);
  }

  Future<Categorie> modifier(
    Categorie categorie,
    int idUtilisateurCourant,
  ) {
    return _serviceCategorie.modifier(categorie, idUtilisateurCourant);
  }

  Future<void> supprimer(int id, int idUtilisateurCourant) {
    return _serviceCategorie.supprimer(id, idUtilisateurCourant);
  }

  Future<Categorie?> obtenirParId(int id) {
    return _serviceCategorie.obtenirParId(id);
  }

  Future<List<Categorie>> obtenirTous() {
    return _serviceCategorie.obtenirTous();
  }
}
