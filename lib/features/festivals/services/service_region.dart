import 'package:festivalmada/shared/models/region.dart';
import 'package:festivalmada/features/festivals/repositories/depot_festival.dart';
import 'package:festivalmada/features/festivals/repositories/depot_region.dart';

class ServiceRegion {
  ServiceRegion({
    DepotRegion? depotRegion,
    DepotFestival? depotFestival,
  })  : _depotRegion = depotRegion ?? DepotRegion(),
        _depotFestival = depotFestival ?? DepotFestival();

  final DepotRegion _depotRegion;
  final DepotFestival _depotFestival;

  Future<Region> ajouter(Region region) async {
    _verifierNom(region.nom);
    return _depotRegion.ajouter(region);
  }

  Future<Region> modifier(Region region) async {
    _verifierIdentifiant(region.id);
    _verifierNom(region.nom);
    return _depotRegion.modifier(region);
  }

  Future<void> supprimer(int id) async {
    final region = await _depotRegion.obtenirParId(id);
    if (region == null) {
      throw ArgumentError('Région introuvable.');
    }
    await _verifierRegionNonUtilisee(id);
    await _depotRegion.supprimer(id);
  }

  Future<Region?> obtenirParId(int id) {
    return _depotRegion.obtenirParId(id);
  }

  Future<List<Region>> obtenirTous() {
    return _depotRegion.obtenirTous();
  }

  void _verifierNom(String nom) {
    if (nom.trim().isEmpty) {
      throw ArgumentError('Le nom de la région est obligatoire.');
    }
  }

  void _verifierIdentifiant(int? id) {
    if (id == null) {
      throw ArgumentError('L\'identifiant de la région est obligatoire.');
    }
  }

  Future<void> _verifierRegionNonUtilisee(int idRegion) async {
    final festivals = await _depotFestival.obtenirTous();
    final regionUtilisee = festivals.any(
      (festival) => festival.idRegion == idRegion,
    );
    if (regionUtilisee) {
      throw ArgumentError(
        'Impossible de supprimer une région associée à un festival.',
      );
    }
  }
}
