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
import 'package:festivalmada/shared/utils/enumerations.dart';
import 'package:festivalmada/shared/utils/gestion_erreurs.dart';
import 'package:festivalmada/shared/utils/messages_flottants.dart';
import 'package:festivalmada/shared/utils/navigation_retour.dart';
import 'package:festivalmada/shared/widgets/ecran_avec_retour.dart';
import 'package:festivalmada/shared/widgets/etat_erreur.dart';
import 'package:festivalmada/shared/widgets/indicateur_chargement.dart';

class AjouterFestivalView extends StatefulWidget {
  const AjouterFestivalView({
    super.key,
    required this.etatAuthentification,
  });

  final EtatAuthentification etatAuthentification;

  @override
  State<AjouterFestivalView> createState() => _AjouterFestivalViewState();
}

class _AjouterFestivalViewState extends State<AjouterFestivalView> {
  final ControleurFestival _controleurFestival = ControleurFestival();
  final ControleurRegion _controleurRegion = ControleurRegion();
  final ControleurCategorie _controleurCategorie = ControleurCategorie();

  bool _chargement = true;
  bool _enregistrement = false;
  String? _messageErreur;
  List<Region> _regions = [];
  List<Categorie> _categories = [];

  @override
  void initState() {
    super.initState();
    _chargerReferences();
  }

  Future<void> _chargerReferences() async {
    setState(() {
      _chargement = true;
      _messageErreur = null;
    });

    try {
      final regions = await _controleurRegion.obtenirTous();
      final categories = await _controleurCategorie.obtenirTous();

      if (!mounted) {
        return;
      }

      setState(() {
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

  Future<void> _creerFestival(DonneesFormulaireFestival donnees) async {
    if (_enregistrement) {
      return;
    }

    final utilisateur = widget.etatAuthentification.utilisateur;
    if (utilisateur?.id == null) {
      MessagesFlottants.afficherErreur(context, 'Utilisateur non connecté.');
      return;
    }

    final idUtilisateur = utilisateur!.id!;

    setState(() => _enregistrement = true);

    try {
      final festival = Festival(
        nom: donnees.nom,
        description:
            donnees.description.isEmpty ? null : donnees.description,
        dateDebut: donnees.dateDebut,
        dateFin: donnees.dateFin,
        lieu: donnees.lieu,
        image: donnees.image,
        statut: StatutFestival.enAttente,
        idRegion: donnees.idRegion,
        idCategorie: donnees.idCategorie,
        idOrganisateur: idUtilisateur,
        dateCreation: DateTime.now(),
      );

      await _controleurFestival.ajouter(festival, idUtilisateur);
      if (!mounted) {
        return;
      }

      MessagesFlottants.afficherSucces(
        context,
        'Festival créé avec succès. Il est en attente de validation par un administrateur.',
      );

      NavigationRetour.retour(
        context,
        routeSecours: ApplicationRoutes.festivals,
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
      routeSecours: ApplicationRoutes.festivals,
      child: Scaffold(
      appBar: NavigationRetour.appBar(
        context: context,
        titre: 'Ajouter un festival',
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
        onReessayer: _chargerReferences,
      );
    }

    return FormulaireFestival(
      regions: _regions,
      categories: _categories,
      chargement: _enregistrement,
      libelleBouton: 'Créer le festival',
      onSoumettre: _creerFestival,
      onRechargerReferences: _chargerReferences,
    );
  }
}
