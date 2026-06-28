import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:festivalmada/features/authentification/services/etat_authentification.dart';
import 'package:festivalmada/features/festivals/controllers/controleur_festival.dart';
import 'package:festivalmada/features/programmes/controllers/controleur_programme.dart';
import 'package:festivalmada/features/programmes/widgets/carte_programme.dart';
import 'package:festivalmada/shared/constantes/textes_etats.dart';
import 'package:festivalmada/shared/widgets/etat_erreur.dart';
import 'package:festivalmada/shared/widgets/etat_vide.dart';
import 'package:festivalmada/shared/config/application_routes.dart';
import 'package:festivalmada/shared/models/festival.dart';
import 'package:festivalmada/shared/models/programme.dart';
import 'package:festivalmada/shared/utils/enumerations.dart';
import 'package:festivalmada/shared/utils/gestion_erreurs.dart';
import 'package:festivalmada/shared/utils/navigation_retour.dart';
import 'package:festivalmada/shared/widgets/ecran_avec_retour.dart';
import 'package:festivalmada/shared/widgets/indicateur_chargement.dart';

class ListeProgrammesView extends StatefulWidget {
  const ListeProgrammesView({
    super.key,
    required this.idFestival,
    required this.etatAuthentification,
  });

  final int idFestival;
  final EtatAuthentification etatAuthentification;

  @override
  State<ListeProgrammesView> createState() => _ListeProgrammesViewState();
}

class _ListeProgrammesViewState extends State<ListeProgrammesView> {
  final ControleurProgramme _controleurProgramme = ControleurProgramme();
  final ControleurFestival _controleurFestival = ControleurFestival();

  bool _chargement = true;
  String? _messageErreur;
  Festival? _festival;
  List<Programme> _programmes = [];

  bool get _peutModifier {
    final utilisateur = widget.etatAuthentification.utilisateur;
    final festival = _festival;
    if (utilisateur == null || festival == null || utilisateur.id == null) {
      return false;
    }
    if (utilisateur.role == RoleUtilisateur.administrateur) {
      return true;
    }
    return utilisateur.role == RoleUtilisateur.organisateur &&
        festival.idOrganisateur == utilisateur.id;
  }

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
      final festival =
          await _controleurFestival.obtenirParId(widget.idFestival);
      if (festival == null) {
        throw ArgumentError('Festival introuvable.');
      }

      final programmes =
          await _controleurProgramme.obtenirParFestival(widget.idFestival);

      if (!mounted) {
        return;
      }

      setState(() {
        _festival = festival;
        _programmes = programmes;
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

  Future<void> _ouvrirAjout() async {
    await context.push(
      ApplicationRoutes.ajouterProgramme(widget.idFestival),
    );
    if (mounted) {
      await _chargerDonnees();
    }
  }

  @override
  Widget build(BuildContext context) {
    final festival = _festival;

    return EcranAvecRetour(
      routeSecours: ApplicationRoutes.detailFestival(widget.idFestival),
      child: Scaffold(
      appBar: NavigationRetour.appBar(
        context: context,
        titre: festival != null
            ? 'Programme — ${festival.nom}'
            : 'Programme du festival',
      ),
      floatingActionButton: _peutModifier
          ? FloatingActionButton.extended(
              onPressed: _chargement ? null : _ouvrirAjout,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Ajouter'),
            )
          : null,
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

    if (_programmes.isEmpty) {
      return EtatVide(
        centrer: true,
        titre: TextesEtats.programmeVideTitre,
        message: _peutModifier
            ? 'Ajoutez la première activité au programme de ce festival.'
            : 'Aucune activité n\'a encore été planifiée pour ce festival.',
        icone: Icons.event_note_outlined,
      );
    }

    return RefreshIndicator(
      onRefresh: _chargerDonnees,
      child: LayoutBuilder(
        builder: (context, contraintes) {
          final largeurMax = contraintes.maxWidth > 720 ? 720.0 : null;

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
            itemCount: _programmes.length,
            itemBuilder: (context, index) {
              final programme = _programmes[index];
              final carte = CarteProgramme(
                programme: programme,
                estDernier: index == _programmes.length - 1,
                onAppuyer: programme.id == null
                    ? null
                    : () async {
                        await context.push(
                          ApplicationRoutes.detailProgramme(
                            widget.idFestival,
                            programme.id!,
                          ),
                        );
                        if (mounted) {
                          await _chargerDonnees();
                        }
                      },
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
