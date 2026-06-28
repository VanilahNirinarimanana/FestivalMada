import 'package:flutter/material.dart';

import 'package:festivalmada/features/authentification/services/etat_authentification.dart';
import 'package:festivalmada/features/festivals/controllers/controleur_categorie.dart';
import 'package:festivalmada/features/festivals/controllers/controleur_festival.dart';
import 'package:festivalmada/features/festivals/controllers/controleur_region.dart';
import 'package:festivalmada/features/festivals/widgets/formulaire_festival.dart';
import 'package:festivalmada/shared/config/application_routes.dart';
import 'package:festivalmada/shared/models/categorie.dart';
import 'package:festivalmada/shared/models/festival.dart';
import 'package:festivalmada/shared/models/region.dart';
import 'package:festivalmada/shared/utils/gestion_erreurs.dart';
import 'package:festivalmada/shared/utils/messages_flottants.dart';
import 'package:festivalmada/shared/utils/navigation_retour.dart';
import 'package:festivalmada/shared/widgets/ecran_avec_retour.dart';
import 'package:festivalmada/shared/widgets/etat_erreur.dart';
import 'package:festivalmada/shared/widgets/indicateur_chargement.dart';

class ModifierFestivalView extends StatefulWidget {
  const ModifierFestivalView({
    super.key,
    required this.idFestival,
    required this.etatAuthentification,
  });

  final int idFestival;
  final EtatAuthentification etatAuthentification;

  @override
  State<ModifierFestivalView> createState() => _ModifierFestivalViewState();
}

class _ModifierFestivalViewState extends State<ModifierFestivalView> {
  final ControleurFestival _controleurFestival = ControleurFestival();
  final ControleurRegion _controleurRegion = ControleurRegion();
  final ControleurCategorie _controleurCategorie = ControleurCategorie();

  bool _chargement = true;
  bool _enregistrement = false;
  String? _messageErreur;
  Festival? _festival;
  List<Region> _regions = [];
  List<Categorie> _categories = [];

  @override
  void initState() {
    super.initState();
    _chargerDonnees();
  }

  Future<void> _chargerDonnees() async {
    setState(() {
      _chargement = true;
      _messageErreur = null;
    });

    try {
      final festival = await _controleurFestival.obtenirParId(widget.idFestival);
      if (festival == null) {
        throw ArgumentError('Festival introuvable.');
      }

      final regions = await _controleurRegion.obtenirTous();
      final categories = await _controleurCategorie.obtenirTous();

      if (!mounted) {
        return;
      }

      setState(() {
        _festival = festival;
        _regions = regions;
        _categories = categories;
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

  Future<void> _modifierFestival(DonneesFormulaireFestival donnees) async {
    if (_enregistrement) {
      return;
    }

    final utilisateur = widget.etatAuthentification.utilisateur;
    final festival = _festival;
    if (utilisateur?.id == null || festival == null) {
      MessagesFlottants.afficherErreur(
        context,
        'Impossible de modifier ce festival.',
      );
      return;
    }

    setState(() => _enregistrement = true);

    try {
      final festivalModifie = festival.copyWith(
        nom: donnees.nom,
        description:
            donnees.description.isEmpty ? null : donnees.description,
        dateDebut: donnees.dateDebut,
        dateFin: donnees.dateFin,
        lieu: donnees.lieu,
        image: donnees.image,
        idRegion: donnees.idRegion,
        idCategorie: donnees.idCategorie,
      );

      await _controleurFestival.modifier(
        festivalModifie,
        utilisateur!.id!,
      );

      if (!mounted) {
        return;
      }

      MessagesFlottants.afficherSucces(context, 'Festival modifié avec succès.');
      NavigationRetour.retour(
        context,
        routeSecours: ApplicationRoutes.detailFestival(widget.idFestival),
      );
    } on Object catch (erreur) {
      MessagesFlottants.afficherErreur(
        context,
        GestionErreurs.messageUtilisateur(erreur),
      );
    } finally {
      if (mounted) {
        setState(() => _enregistrement = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return EcranAvecRetour(
      routeSecours: ApplicationRoutes.detailFestival(widget.idFestival),
      child: Scaffold(
      appBar: NavigationRetour.appBar(
        context: context,
        titre: 'Modifier le festival',
      ),
      body: _construireCorps(),
      ),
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

    return FormulaireFestival(
      festivalInitial: _festival,
      regions: _regions,
      categories: _categories,
      chargement: _enregistrement,
      libelleBouton: 'Enregistrer les modifications',
      onSoumettre: _modifierFestival,
      onRechargerReferences: _chargerDonnees,
    );
  }
}
