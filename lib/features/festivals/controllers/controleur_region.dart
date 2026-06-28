import 'package:festivalmada/shared/models/region.dart';
import 'package:festivalmada/features/festivals/services/service_region.dart';

class ControleurRegion {
  factory ControleurRegion({ServiceRegion? serviceRegion}) {
    if (serviceRegion != null) {
      return ControleurRegion._(serviceRegion);
    }
    return _instance;
  }

  ControleurRegion._(this._serviceRegion);

  static final ControleurRegion _instance =
      ControleurRegion._(ServiceRegion());

  final ServiceRegion _serviceRegion;

  Future<Region> ajouter(
    Region region,
    int idUtilisateurCourant,
  ) {
    return _serviceRegion.ajouter(region, idUtilisateurCourant);
  }

  Future<Region> modifier(
    Region region,
    int idUtilisateurCourant,
  ) {
    return _serviceRegion.modifier(region, idUtilisateurCourant);
  }

  Future<void> supprimer(int id, int idUtilisateurCourant) {
    return _serviceRegion.supprimer(id, idUtilisateurCourant);
  }

  Future<Region?> obtenirParId(int id) {
    return _serviceRegion.obtenirParId(id);
  }

  Future<List<Region>> obtenirTous() {
    return _serviceRegion.obtenirTous();
  }
}
