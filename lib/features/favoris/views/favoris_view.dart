import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:festivalmada/features/authentification/controllers/controleur_utilisateur.dart';
import 'package:festivalmada/features/authentification/services/etat_authentification.dart';
import 'package:festivalmada/features/favoris/controllers/controleur_favori.dart';
import 'package:festivalmada/features/favoris/services/notificateur_favoris.dart';
import 'package:festivalmada/features/notifications/widgets/bouton_notifications.dart';
import 'package:festivalmada/features/favoris/widgets/bouton_favori_anime.dart';
import 'package:festivalmada/features/favoris/widgets/etat_vide_favori.dart';
import 'package:festivalmada/shared/utils/gestion_erreurs.dart';
import 'package:festivalmada/shared/widgets/etat_erreur.dart';
import 'package:festivalmada/features/festivals/controllers/controleur_categorie.dart';
import 'package:festivalmada/features/festivals/controllers/controleur_festival.dart';
import 'package:festivalmada/features/festivals/controllers/controleur_region.dart';
import 'package:festivalmada/shared/config/application_routes.dart';
import 'package:festivalmada/shared/widgets/indicateur_chargement.dart';
import 'package:festivalmada/shared/models/favori.dart';
import 'package:festivalmada/shared/models/festival.dart';
import 'package:festivalmada/shared/widgets/carte_festival.dart';

class FavorisView extends StatefulWidget {
  const FavorisView({
    super.key,
    required this.etatAuthentification,
  });

  final EtatAuthentification etatAuthentification;

  @override
  State<FavorisView> createState() => _FavorisViewState();
}

class _FavorisViewState extends State<FavorisView> {
  final ControleurFavori _controleurFavori = ControleurFavori();
  final ControleurFestival _controleurFestival = ControleurFestival();
  final ControleurRegion _controleurRegion = ControleurRegion();
  final ControleurCategorie _controleurCategorie = ControleurCategorie();
  final ControleurUtilisateur _controleurUtilisateur = ControleurUtilisateur();

  bool _chargement = true;
  String? _messageErreur;
  List<Favori> _favoris = [];
  Map<int, Festival> _festivals = {};
  Map<int, String> _nomsRegions = {};
  Map<int, String> _nomsCategories = {};
  Map<int, String> _nomsOrganisateurs = {};

  @override
  void initState() {
    super.initState();
    NotificateurFavoris.instance.addListener(_surChangementFavoris);
    _chargerDonnees();
  }

  @override
  void dispose() {
    NotificateurFavoris.instance.removeListener(_surChangementFavoris);
    super.dispose();
  }

  List<Favori> get _favorisAffichables {
    return _favoris.where((favori) {
      final festival = _festivals[favori.idFestival];
      return festival != null && festival.id != null;
    }).toList(growable: false);
  }

  void _surChangementFavoris() {
    _chargerDonnees();
  }

  Future<void> _chargerDonnees() async {
    final idUtilisateur = widget.etatAuthentification.utilisateur?.id;
    if (idUtilisateur == null) {
      if (mounted) {
        setState(() {
          _chargement = false;
          _messageErreur =
              'Session expirée. Reconnectez-vous pour voir vos favoris.';
          _favoris = [];
          _festivals = {};
        });
      }
      return;
    }

    setState(() {
      _chargement = true;
      _messageErreur = null;
    });

    try {
      final favoris =
          await _controleurFavori.obtenirParUtilisateur(idUtilisateur);
      final festivals = await _controleurFestival.obtenirTous();
      final regions = await _controleurRegion.obtenirTous();
      final categories = await _controleurCategorie.obtenirTous();
      final idsOrganisateurs = festivals
          .map((festival) => festival.idOrganisateur)
          .toSet();
      final nomsOrganisateurs =
          await _controleurUtilisateur.obtenirNomsParIds(idsOrganisateurs);

      if (!mounted) {
        return;
      }

      setState(() {
        _favoris = favoris;
        _festivals = {
          for (final festival in festivals)
            if (festival.id != null) festival.id!: festival,
        };
        _nomsRegions = {
          for (final region in regions)
            if (region.id != null) region.id!: region.nom,
        };
        _nomsCategories = {
          for (final categorie in categories)
            if (categorie.id != null) categorie.id!: categorie.nom,
        };
        _nomsOrganisateurs = nomsOrganisateurs;
      });
    } catch (erreur) {
      if (!mounted) {
        return;
      }
      setState(() {
        _messageErreur = GestionErreurs.messageUtilisateur(erreur);
      });
    } finally {
      if (mounted) {
        setState(() => _chargement = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Favoris'),
        actions: const [
          BoutonNotifications(),
          SizedBox(width: 8),
        ],
      ),
      body: _construireCorps(),
    );
  }

  Widget _construireCorps() {
    if (_chargement) {
      return const IndicateurChargement();
    }

    if (_messageErreur != null) {
      return EtatErreur(
        message: _messageErreur!,
        onReessayer: _chargerDonnees,
      );
    }

    if (_favorisAffichables.isEmpty) {
      return const EtatVideFavori();
    }

    final idUtilisateur = widget.etatAuthentification.utilisateur!.id!;
    final favoris = _favorisAffichables;

    return RefreshIndicator(
      onRefresh: _chargerDonnees,
      child: LayoutBuilder(
        builder: (context, contraintes) {
          final largeurMax = contraintes.maxWidth > 720 ? 720.0 : null;

          return ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            itemCount: favoris.length,
            separatorBuilder: (context, index) => const SizedBox(height: 20),
            itemBuilder: (context, index) {
              final favori = favoris[index];
              final festival = _festivals[favori.idFestival]!;

              final carte = Stack(
                clipBehavior: Clip.none,
                children: [
                  CarteFestival(
                    festival: festival,
                    nomRegion: _nomsRegions[festival.idRegion] ?? '',
                    nomCategorie:
                        _nomsCategories[festival.idCategorie] ?? '',
                    nomOrganisateur:
                        _nomsOrganisateurs[festival.idOrganisateur] ?? '',
                    onVoir: () async {
                      await context.push(
                        ApplicationRoutes.detailFestival(festival.id!),
                      );
                      if (mounted) {
                        await _chargerDonnees();
                      }
                    },
                  ),
                  Positioned(
                    top: 12,
                    right: 12,
                    child: BoutonFavoriAnime(
                      idFestival: festival.id!,
                      idUtilisateur: idUtilisateur,
                      estFavoriInitial: true,
                      afficherFond: true,
                      onChanged: (_) => _chargerDonnees(),
                    ),
                  ),
                ],
              );

              if (largeurMax != null) {
                return Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: largeurMax),
                    child: carte,
                  ),
                );
              }

              return carte;
            },
          );
        },
      ),
    );
  }
}
