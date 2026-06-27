import 'package:festivalmada/shared/models/favori.dart';
import 'package:festivalmada/features/favoris/repositories/depot_favori.dart';
import 'package:festivalmada/features/festivals/repositories/depot_festival.dart';
import 'package:festivalmada/features/authentification/repositories/depot_utilisateur.dart';

class ServiceFavori {
  ServiceFavori({
    DepotFavori? depotFavori,
    DepotUtilisateur? depotUtilisateur,
    DepotFestival? depotFestival,
  })  : _depotFavori = depotFavori ?? DepotFavori(),
        _depotUtilisateur = depotUtilisateur ?? DepotUtilisateur(),
        _depotFestival = depotFestival ?? DepotFestival();

  final DepotFavori _depotFavori;
  final DepotUtilisateur _depotUtilisateur;
  final DepotFestival _depotFestival;

  Future<Favori> ajouter(Favori favori) async {
    await _verifierReferences(favori);
    await _verifierFavoriNonDuplique(
      idUtilisateur: favori.idUtilisateur,
      idFestival: favori.idFestival,
    );

    final favoriAvecDate = favori.copyWith(dateAjout: DateTime.now());
    return _depotFavori.ajouter(favoriAvecDate);
  }

  Future<Favori> modifier(Favori favori) async {
    _verifierIdentifiant(favori.id);
    await _verifierReferences(favori);
    await _verifierFavoriNonDuplique(
      idUtilisateur: favori.idUtilisateur,
      idFestival: favori.idFestival,
      idExclu: favori.id,
    );
    return _depotFavori.modifier(favori);
  }

  Future<void> supprimer(int id) async {
    final favori = await _depotFavori.obtenirParId(id);
    if (favori == null) {
      throw ArgumentError('Favori introuvable.');
    }
    await _depotFavori.supprimer(id);
  }

  Future<Favori?> obtenirParId(int id) {
    return _depotFavori.obtenirParId(id);
  }

  Future<List<Favori>> obtenirTous() {
    return _depotFavori.obtenirTous();
  }

  void _verifierIdentifiant(int? id) {
    if (id == null) {
      throw ArgumentError('L\'identifiant du favori est obligatoire.');
    }
  }

  Future<void> _verifierReferences(Favori favori) async {
    final utilisateur =
        await _depotUtilisateur.obtenirParId(favori.idUtilisateur);
    if (utilisateur == null) {
      throw ArgumentError('L\'utilisateur est introuvable.');
    }

    final festival = await _depotFestival.obtenirParId(favori.idFestival);
    if (festival == null) {
      throw ArgumentError('Le festival est introuvable.');
    }
  }

  Future<void> _verifierFavoriNonDuplique({
    required int idUtilisateur,
    required int idFestival,
    int? idExclu,
  }) async {
    final favoris = await _depotFavori.obtenirTous();
    final favoriExiste = favoris.any(
      (favori) =>
          favori.idUtilisateur == idUtilisateur &&
          favori.idFestival == idFestival &&
          favori.id != idExclu,
    );

    if (favoriExiste) {
      throw ArgumentError('Ce favori existe déjà.');
    }
  }
}
