import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:festivalmada/features/accueil/controllers/controleur_accueil.dart';
import 'package:festivalmada/features/accueil/services/donnees_accueil.dart';
import 'package:festivalmada/features/accueil/widgets/carte_festival_accueil.dart';
import 'package:festivalmada/features/accueil/widgets/en_tete_accueil.dart';
import 'package:festivalmada/shared/constantes/textes_etats.dart';
import 'package:festivalmada/shared/widgets/etat_erreur.dart';
import 'package:festivalmada/shared/widgets/etat_vide.dart';
import 'package:festivalmada/shared/widgets/barre_recherche.dart';
import 'package:festivalmada/features/accueil/widgets/section_categories.dart';
import 'package:festivalmada/features/accueil/widgets/section_festival_vedette.dart';
import 'package:festivalmada/features/accueil/widgets/section_festivals_a_venir.dart';
import 'package:festivalmada/features/accueil/widgets/section_festivals_populaires.dart';
import 'package:festivalmada/features/authentification/services/etat_authentification.dart';
import 'package:festivalmada/features/notifications/widgets/bouton_notifications.dart';
import 'package:festivalmada/shared/config/application_routes.dart';
import 'package:festivalmada/shared/utils/gestion_erreurs.dart';
import 'package:festivalmada/shared/widgets/indicateur_chargement.dart';

class AccueilView extends StatefulWidget {
  const AccueilView({
    super.key,
    required this.etatAuthentification,
  });

  final EtatAuthentification etatAuthentification;

  @override
  State<AccueilView> createState() => _AccueilViewState();
}

class _AccueilViewState extends State<AccueilView> {
  final ControleurAccueil _controleurAccueil = ControleurAccueil();
  final TextEditingController _controleurRecherche = TextEditingController();

  static const Duration _delaiRecherche = Duration(milliseconds: 350);

  bool _chargement = true;
  String? _messageErreur;
  DonneesAccueil? _donnees;
  int? _idCategorieSelectionnee;
  Timer? _minuteurRecherche;

  bool get _rechercheActive => _controleurRecherche.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _chargerDonnees();
  }

  @override
  void dispose() {
    _minuteurRecherche?.cancel();
    _controleurRecherche.dispose();
    super.dispose();
  }

  Future<void> _chargerDonnees() async {
    setState(() {
      _chargement = true;
      _messageErreur = null;
    });

    try {
      final donnees = await _controleurAccueil.chargerAccueil(
        terme: _controleurRecherche.text,
        idCategorie: _idCategorieSelectionnee,
      );

      if (!mounted) {
        return;
      }

      setState(() => _donnees = donnees);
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

  void _planifierRecherche(String valeur) {
    _minuteurRecherche?.cancel();
    _minuteurRecherche = Timer(_delaiRecherche, _chargerDonnees);
  }

  void _reinitialiserRecherche() {
    _minuteurRecherche?.cancel();
    _controleurRecherche.clear();
    setState(() {});
    _chargerDonnees();
  }

  void _selectionnerCategorie(int? idCategorie) {
    setState(() => _idCategorieSelectionnee = idCategorie);
    _chargerDonnees();
  }

  Future<void> _ouvrirFestival(FestivalAccueil festivalAccueil) async {
    final id = festivalAccueil.festival.id;
    if (id == null) {
      return;
    }

    await context.push(ApplicationRoutes.detailFestival(id));

    if (mounted) {
      await _chargerDonnees();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        toolbarHeight: 88,
        title: const EnTeteAccueil(),
        titleSpacing: 16,
        actions: const [
          BoutonNotifications(),
          SizedBox(width: 8),
        ],
      ),
      body: _construireCorps(),
    );
  }

  Widget _construireCorps() {
    if (_chargement && _donnees == null) {
      return const IndicateurChargement();
    }

    if (_messageErreur != null) {
      return EtatErreur(
        message: _messageErreur!,
        onReessayer: _chargerDonnees,
      );
    }

    final donnees = _donnees;
    if (donnees == null) {
      return const IndicateurChargement();
    }

    if (donnees.aucunFestival && !_rechercheActive) {
      return RefreshIndicator(
        onRefresh: _chargerDonnees,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            BarreRecherche(
              controleur: _controleurRecherche,
              indication: 'Rechercher par nom, lieu, région…',
              onChanged: _planifierRecherche,
              onSubmitted: (_) => _chargerDonnees(),
            ),
            const SizedBox(height: 48),
            const EtatVideListe(
              titre: TextesEtats.accueilVideTitre,
              message: TextesEtats.accueilVideMessage,
              icone: Icons.celebration_outlined,
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _chargerDonnees,
      child: LayoutBuilder(
        builder: (context, contraintes) {
          final largeurMax = contraintes.maxWidth > 720 ? 720.0 : null;

          final contenu = CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                sliver: SliverToBoxAdapter(
                  child: BarreRecherche(
                    controleur: _controleurRecherche,
                    indication: 'Rechercher par nom, lieu, région…',
                    onChanged: _planifierRecherche,
                    onSubmitted: (_) => _chargerDonnees(),
                  ),
                ),
              ),
              if (_chargement)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.only(top: 16),
                    child: Center(
                      child: IndicateurChargement.compact(),
                    ),
                  ),
                ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
                sliver: SliverToBoxAdapter(
                  child: SectionCategories(
                    categories: donnees.categories,
                    idCategorieSelectionnee: _idCategorieSelectionnee,
                    onCategorieSelectionnee: _selectionnerCategorie,
                  ),
                ),
              ),
              if (_rechercheActive) ...[
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 28, 16, 8),
                  sliver: SliverToBoxAdapter(
                    child: Text(
                      'Résultats de recherche',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                ),
                if (donnees.resultatsRecherche.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: EtatVide(
                      centrer: true,
                      titre: TextesEtats.rechercheVideTitre,
                      message: TextesEtats.rechercheVideMessage,
                      icone: Icons.search_off_rounded,
                      libelleAction: TextesEtats.reinitialiserFiltres,
                      onAction: _reinitialiserRecherche,
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    sliver: SliverList.separated(
                      itemCount: donnees.resultatsRecherche.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 14),
                      itemBuilder: (context, index) {
                        final festivalAccueil =
                            donnees.resultatsRecherche[index];
                        return CarteFestivalAccueil(
                          festivalAccueil: festivalAccueil,
                          largeur: double.infinity,
                          onAppuyer: () => _ouvrirFestival(festivalAccueil),
                        );
                      },
                    ),
                  ),
              ] else if (_idCategorieSelectionnee != null &&
                  donnees.festivalVedette == null &&
                  donnees.festivalsAVenir.isEmpty &&
                  donnees.festivalsPopulaires.isEmpty) ...[
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: EtatVide(
                    centrer: true,
                    titre: TextesEtats.categorieVideTitre,
                    message: TextesEtats.categorieVideMessage,
                    icone: Icons.category_outlined,
                    libelleAction: TextesEtats.reinitialiserFiltres,
                    onAction: () => _selectionnerCategorie(null),
                  ),
                ),
              ] else ...[
                if (donnees.festivalVedette != null)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 28, 16, 0),
                    sliver: SliverToBoxAdapter(
                      child: SectionFestivalVedette(
                        festivalAccueil: donnees.festivalVedette!,
                        onAppuyer: () =>
                            _ouvrirFestival(donnees.festivalVedette!),
                      ),
                    ),
                  ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 28, 16, 0),
                  sliver: SliverToBoxAdapter(
                    child: SectionFestivalsAVenir(
                      festivals: donnees.festivalsAVenir,
                      onFestivalSelectionne: _ouvrirFestival,
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 28, 16, 24),
                  sliver: SliverToBoxAdapter(
                    child: SectionFestivalsPopulaires(
                      festivals: donnees.festivalsPopulaires,
                      onFestivalSelectionne: _ouvrirFestival,
                    ),
                  ),
                ),
              ],
            ],
          );

          if (largeurMax != null) {
            return Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: largeurMax),
                child: contenu,
              ),
            );
          }

          return contenu;
        },
      ),
    );
  }
}
