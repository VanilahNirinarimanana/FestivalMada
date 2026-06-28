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

class AjouterProgrammeView extends StatefulWidget {
  const AjouterProgrammeView({
    super.key,
    required this.idFestival,
    required this.etatAuthentification,
  });

  final int idFestival;
  final EtatAuthentification etatAuthentification;

  @override
  State<AjouterProgrammeView> createState() => _AjouterProgrammeViewState();
}

class _AjouterProgrammeViewState extends State<AjouterProgrammeView> {
  final ControleurProgramme _controleurProgramme = ControleurProgramme();

  bool _enregistrement = false;

  Future<void> _creerProgramme(DonneesFormulaireProgramme donnees) async {
    if (_enregistrement) {
      return;
    }

    final utilisateur = widget.etatAuthentification.utilisateur;
    if (utilisateur?.id == null) {
      MessagesFlottants.afficherErreur(context, 'Utilisateur non connecté.');
      return;
    }

    setState(() => _enregistrement = true);

    try {
      final programme = Programme(
        titre: donnees.titre,
        description:
            donnees.description.isEmpty ? null : donnees.description,
        heureDebut: donnees.heureDebut,
        heureFin: donnees.heureFin,
        idFestival: widget.idFestival,
      );

      await _controleurProgramme.ajouter(
        programme,
        utilisateur!.id!,
      );

      if (!mounted) {
        return;
      }

      MessagesFlottants.afficherSucces(context, 'Programme ajouté avec succès.');

      NavigationRetour.retour(
        context,
        routeSecours: ApplicationRoutes.listeProgrammes(widget.idFestival),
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
      routeSecours: ApplicationRoutes.listeProgrammes(widget.idFestival),
      child: Scaffold(
      appBar: NavigationRetour.appBar(
        context: context,
        titre: 'Ajouter une activité',
      ),
      body: FormulaireProgramme(
        chargement: _enregistrement,
        libelleBouton: 'Ajouter au programme',
        onSoumettre: _creerProgramme,
      ),
      ),
    );
  }
}
