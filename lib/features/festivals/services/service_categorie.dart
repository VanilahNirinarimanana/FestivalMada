import 'package:festivalmada/shared/models/categorie.dart';
import 'package:festivalmada/features/festivals/repositories/depot_categorie.dart';
import 'package:festivalmada/features/festivals/repositories/depot_festival.dart';

class ServiceCategorie {
  ServiceCategorie({
    DepotCategorie? depotCategorie,
    DepotFestival? depotFestival,
  })  : _depotCategorie = depotCategorie ?? DepotCategorie(),
        _depotFestival = depotFestival ?? DepotFestival();

  final DepotCategorie _depotCategorie;
  final DepotFestival _depotFestival;

  Future<Categorie> ajouter(Categorie categorie) async {
    _verifierNom(categorie.nom);
    return _depotCategorie.ajouter(categorie);
  }

  Future<Categorie> modifier(Categorie categorie) async {
    _verifierIdentifiant(categorie.id);
    _verifierNom(categorie.nom);
    return _depotCategorie.modifier(categorie);
  }

  Future<void> supprimer(int id) async {
    final categorie = await _depotCategorie.obtenirParId(id);
    if (categorie == null) {
      throw ArgumentError('Catégorie introuvable.');
    }
    await _verifierCategorieNonUtilisee(id);
    await _depotCategorie.supprimer(id);
  }

  Future<Categorie?> obtenirParId(int id) {
    return _depotCategorie.obtenirParId(id);
  }

  Future<List<Categorie>> obtenirTous() {
    return _depotCategorie.obtenirTous();
  }

  void _verifierNom(String nom) {
    if (nom.trim().isEmpty) {
      throw ArgumentError('Le nom de la catégorie est obligatoire.');
    }
  }

  void _verifierIdentifiant(int? id) {
    if (id == null) {
      throw ArgumentError('L\'identifiant de la catégorie est obligatoire.');
    }
  }

  Future<void> _verifierCategorieNonUtilisee(int idCategorie) async {
    final festivals = await _depotFestival.obtenirTous();
    final categorieUtilisee = festivals.any(
      (festival) => festival.idCategorie == idCategorie,
    );
    if (categorieUtilisee) {
      throw ArgumentError(
        'Impossible de supprimer une catégorie associée à un festival.',
      );
    }
  }
}
