import 'package:festivalmada/features/favoris/repositories/depot_favori.dart';
import 'package:festivalmada/features/favoris/services/notificateur_favoris.dart';
import 'package:festivalmada/features/festivals/repositories/depot_festival.dart';
import 'package:festivalmada/features/authentification/repositories/depot_utilisateur.dart';
import 'package:festivalmada/shared/models/favori.dart';
import 'package:festivalmada/shared/utils/gestion_erreurs.dart';
class ServiceFavori {
  ServiceFavori({
    DepotFavori? depotFavori,
    DepotUtilisateur? depotUtilisateur,
    DepotFestival? depotFestival,
    NotificateurFavoris? notificateurFavoris,
  })  : _depotFavori = depotFavori ?? DepotFavori(),
        _depotUtilisateur = depotUtilisateur ?? DepotUtilisateur(),
        _depotFestival = depotFestival ?? DepotFestival(),
        _notificateurFavoris =
            notificateurFavoris ?? NotificateurFavoris.instance;

  final DepotFavori _depotFavori;
  final DepotUtilisateur _depotUtilisateur;
  final DepotFestival _depotFestival;
  final NotificateurFavoris _notificateurFavoris;

  Future<Favori> ajouter(Favori favori) {
    return GestionErreurs.executer(() async {
      await _verifierReferences(favori);
      await _verifierFavoriNonDuplique(
        idUtilisateur: favori.idUtilisateur,
        idFestival: favori.idFestival,
      );

      final favoriAvecDate = favori.copyWith(dateAjout: DateTime.now());
      final favoriCree = await _depotFavori.ajouter(favoriAvecDate);
      _notificateurFavoris.signalerChangement();
      return favoriCree;
    });
  }

  Future<Favori> modifier(Favori favori) {
    return GestionErreurs.executer(() async {
      _verifierIdentifiant(favori.id);
      await _verifierReferences(favori);
      await _verifierFavoriNonDuplique(
        idUtilisateur: favori.idUtilisateur,
        idFestival: favori.idFestival,
        idExclu: favori.id,
      );
      return _depotFavori.modifier(favori);
    });
  }

  Future<void> supprimer(int id, {required int idUtilisateurCourant}) {
    return GestionErreurs.executer(() async {
      final favori = await _depotFavori.obtenirParId(id);
      if (favori == null) {
        throw ArgumentError('Favori introuvable.');
      }
      if (favori.idUtilisateur != idUtilisateurCourant) {
        throw ArgumentError('Vous ne pouvez supprimer que vos propres favoris.');
      }
      await _depotFavori.supprimer(id);
      _notificateurFavoris.signalerChangement();
    });
  }

  Future<Favori> ajouterFavori({
    required int idUtilisateur,
    required int idFestival,
  }) {
    return ajouter(
      Favori(
        idUtilisateur: idUtilisateur,
        idFestival: idFestival,
        dateAjout: DateTime.now(),
      ),
    );
  }

  Future<void> retirerFavori({
    required int idUtilisateur,
    required int idFestival,
  }) async {
    final favori = await _depotFavori.obtenirParUtilisateurEtFestival(
      idUtilisateur: idUtilisateur,
      idFestival: idFestival,
    );
    if (favori == null) {
      throw ArgumentError('Favori introuvable.');
    }
    await supprimer(favori.id!, idUtilisateurCourant: idUtilisateur);
  }

  Future<bool> estFavori({
    required int idUtilisateur,
    required int idFestival,
  }) {
    return _depotFavori.existe(
      idUtilisateur: idUtilisateur,
      idFestival: idFestival,
    );
  }

  Future<List<Favori>> obtenirParUtilisateur(int idUtilisateur) {
    return GestionErreurs.executer(
      () => _depotFavori.obtenirParUtilisateur(idUtilisateur),
    );
  }

  Future<Favori?> obtenirParId(int id) {
    return GestionErreurs.executer(() => _depotFavori.obtenirParId(id));
  }

  Future<List<Favori>> obtenirTous() {
    return GestionErreurs.executer(() => _depotFavori.obtenirTous());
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
    final favoriExiste = await _depotFavori.existe(
      idUtilisateur: idUtilisateur,
      idFestival: idFestival,
    );

    if (favoriExiste && idExclu == null) {
      throw ArgumentError('Ce favori existe déjà.');
    }

    if (idExclu != null) {
      final favori = await _depotFavori.obtenirParUtilisateurEtFestival(
        idUtilisateur: idUtilisateur,
        idFestival: idFestival,
      );
      if (favori != null && favori.id != idExclu) {
        throw ArgumentError('Ce favori existe déjà.');
      }
    }
  }
}
