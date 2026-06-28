import 'package:flutter/material.dart';

import 'package:festivalmada/features/authentification/services/etat_authentification.dart';
import 'package:festivalmada/features/programmes/controllers/controleur_programme.dart';
import 'package:festivalmada/features/programmes/widgets/formulaire_programme.dart';
import 'package:festivalmada/shared/config/application_routes.dart';
import 'package:festivalmada/shared/models/programme.dart';
import 'package:festivalmada/shared/utils/gestion_erreurs.dart';
import 'package:festivalmada/shared/utils/messages_flottants.dart';
import 'package:festivalmada/shared/utils/navigation_retour.dart';
import 'package:festivalmada/shared/widgets/ecran_avec_retour.dart';
import 'package:festivalmada/shared/widgets/etat_erreur.dart';
import 'package:festivalmada/shared/widgets/indicateur_chargement.dart';

class ModifierProgrammeView extends StatefulWidget {
  const ModifierProgrammeView({
    super.key,
    required this.idFestival,
    required this.idProgramme,
    required this.etatAuthentification,
  });

  final int idFestival;
  final int idProgramme;
  final EtatAuthentification etatAuthentification;

  @override
  State<ModifierProgrammeView> createState() => _ModifierProgrammeViewState();
}

class _ModifierProgrammeViewState extends State<ModifierProgrammeView> {
  final ControleurProgramme _controleurProgramme = ControleurProgramme();

  bool _chargement = true;
  bool _enregistrement = false;
  String? _messageErreur;
  Programme? _programme;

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
      final programme =
          await _controleurProgramme.obtenirParId(widget.idProgramme);
      if (programme == null) {
        throw ArgumentError('Programme introuvable.');
      }

      if (!mounted) {
        return;
      }

      setState(() => _programme = programme);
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

  Future<void> _modifierProgramme(DonneesFormulaireProgramme donnees) async {
    if (_enregistrement) {
      return;
    }

    final utilisateur = widget.etatAuthentification.utilisateur;
    final programme = _programme;
    if (utilisateur?.id == null || programme == null) {
      MessagesFlottants.afficherErreur(
        context,
        'Impossible de modifier ce programme.',
      );
      return;
    }

    setState(() => _enregistrement = true);

    try {
      final programmeModifie = programme.copyWith(
        titre: donnees.titre,
        description:
            donnees.description.isEmpty ? null : donnees.description,
        heureDebut: donnees.heureDebut,
        heureFin: donnees.heureFin,
      );

      await _controleurProgramme.modifier(
        programmeModifie,
        utilisateur!.id!,
      );

      if (!mounted) {
        return;
      }

      MessagesFlottants.afficherSucces(context, 'Programme modifié avec succès.');
      NavigationRetour.retour(
        context,
        routeSecours: ApplicationRoutes.detailProgramme(
          widget.idFestival,
          widget.idProgramme,
        ),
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
      routeSecours: ApplicationRoutes.detailProgramme(
        widget.idFestival,
        widget.idProgramme,
      ),
      child: Scaffold(
      appBar: NavigationRetour.appBar(
        context: context,
        titre: 'Modifier l\'activité',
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

    return FormulaireProgramme(
      programmeInitial: _programme,
      chargement: _enregistrement,
      libelleBouton: 'Enregistrer les modifications',
      onSoumettre: _modifierProgramme,
    );
  }
}
