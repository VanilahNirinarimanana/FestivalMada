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

  Future<Region> ajouter(Region region) {
    return _serviceRegion.ajouter(region);
  }

  Future<Region> modifier(Region region) {
    return _serviceRegion.modifier(region);
  }

  Future<void> supprimer(int id) {
    return _serviceRegion.supprimer(id);
  }

  Future<Region?> obtenirParId(int id) {
    return _serviceRegion.obtenirParId(id);
  }

  Future<List<Region>> obtenirTous() {
    return _serviceRegion.obtenirTous();
  }
}
