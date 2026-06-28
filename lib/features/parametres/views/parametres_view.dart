import 'package:flutter/material.dart';

import 'package:festivalmada/features/parametres/services/donnees_parametres.dart';
import 'package:festivalmada/features/parametres/services/etat_parametres.dart';
import 'package:festivalmada/shared/utils/messages_flottants.dart';
import 'package:festivalmada/shared/widgets/indicateur_chargement.dart';
import 'package:festivalmada/shared/widgets/logo_application.dart';

class ParametresView extends StatefulWidget {
  const ParametresView({
    super.key,
    required this.etatParametres,
  });

  final EtatParametres etatParametres;

  @override
  State<ParametresView> createState() => _ParametresViewState();
}

class _ParametresViewState extends State<ParametresView> {
  bool _chargement = true;

  @override
  void initState() {
    super.initState();
    _chargerParametres();
  }

  Future<void> _chargerParametres() async {
    if (widget.etatParametres.initialise) {
      if (mounted) {
        setState(() => _chargement = false);
      }
      return;
    }

    await widget.etatParametres.initialiser();
    if (mounted) {
      setState(() => _chargement = false);
    }
  }

  Future<void> _basculerModeSombre(bool valeur) async {
    await widget.etatParametres.definirModeSombre(valeur);
  }

  Future<void> _basculerNotifications(bool valeur) async {
    await widget.etatParametres.definirNotificationsActives(valeur);
    if (!mounted) {
      return;
    }

    MessagesFlottants.afficherAvertissement(
      context,
      valeur
          ? 'Notifications activées.'
          : 'Notifications désactivées.',
    );
  }

  Future<void> _selectionnerLangue() async {
    final langueActuelle = widget.etatParametres.langue;

    final langueChoisie = await showDialog<String>(
      context: context,
      builder: (context) {
        return SimpleDialog(
          title: const Text('Choisir la langue'),
          children: LangueApplication.languesDisponibles.map((code) {
            final selectionnee = code == langueActuelle;
            return SimpleDialogOption(
              onPressed: () => Navigator.of(context).pop(code),
              child: Row(
                children: [
                  Icon(
                    selectionnee
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                    color: selectionnee
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 12),
                  Text(LangueApplication.libellePour(code)),
                ],
              ),
            );
          }).toList(),
        );
      },
    );

    if (langueChoisie == null || langueChoisie == langueActuelle) {
      return;
    }

    await widget.etatParametres.definirLangue(langueChoisie);
    if (!mounted) {
      return;
    }

    MessagesFlottants.afficherAvertissement(
      context,
      'Langue définie sur ${LangueApplication.libellePour(langueChoisie)}.',
    );
  }

  Future<void> _afficherAPropos() async {
    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('À propos'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Center(child: LogoApplication(taille: 96)),
                const SizedBox(height: 16),
                Text(widget.etatParametres.controleur.texteAPropos),
              ],
            ),
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Fermer'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _afficherPolitiqueConfidentialite() async {
    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Politique de confidentialité'),
          content: SingleChildScrollView(
            child: Text(
              widget.etatParametres.controleur.textePolitiqueConfidentialite,
            ),
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Fermer'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _reinitialiserPreferences() async {
    final confirmer = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Réinitialiser les préférences'),
          content: const Text(
            'Toutes vos préférences seront restaurées aux valeurs par défaut. '
            'Cette action est irréversible.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Annuler'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error,
              ),
              child: const Text('Réinitialiser'),
            ),
          ],
        );
      },
    );

    if (confirmer != true || !mounted) {
      return;
    }

    await widget.etatParametres.reinitialiserPreferences();
    if (!mounted) {
      return;
    }

    MessagesFlottants.afficherSucces(context, 'Préférences réinitialisées.');
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.etatParametres,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Paramètres'),
          ),
          body: _chargement
              ? const IndicateurChargement()
              : _construireCorps(),
        );
      },
    );
  }

  Widget _construireCorps() {
    final etat = widget.etatParametres;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return LayoutBuilder(
      builder: (context, contraintes) {
        final contenu = ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            _SectionCarte(
              titre: 'Apparence',
              enfants: [
                SwitchListTile(
                  secondary: Icon(
                    etat.modeSombre
                        ? Icons.dark_mode_outlined
                        : Icons.light_mode_outlined,
                    color: colorScheme.primary,
                  ),
                  title: const Text('Mode sombre'),
                  subtitle: const Text(
                    'Activer le thème sombre de l\'application',
                  ),
                  value: etat.modeSombre,
                  onChanged: _basculerModeSombre,
                ),
              ],
            ),
            _SectionCarte(
              titre: 'Langue',
              enfants: [
                ListTile(
                  leading: Icon(
                    Icons.language_outlined,
                    color: colorScheme.primary,
                  ),
                  title: const Text('Langue de l\'application'),
                  subtitle: Text(LangueApplication.libellePour(etat.langue)),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: _selectionnerLangue,
                ),
              ],
            ),
            _SectionCarte(
              titre: 'Notifications',
              enfants: [
                SwitchListTile(
                  secondary: Icon(
                    Icons.notifications_outlined,
                    color: colorScheme.primary,
                  ),
                  title: const Text('Notifications'),
                  subtitle: const Text(
                    'Recevoir des alertes sur les festivals',
                  ),
                  value: etat.notificationsActives,
                  onChanged: _basculerNotifications,
                ),
              ],
            ),
            _SectionCarte(
              titre: 'À propos',
              enfants: [
                ListTile(
                  leading: Icon(
                    Icons.info_outline_rounded,
                    color: colorScheme.primary,
                  ),
                  title: const Text('À propos de FestivalMada'),
                  subtitle: const Text('Découvrez la mission de l\'application'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: _afficherAPropos,
                ),
              ],
            ),
            _SectionCarte(
              titre: 'Politique de confidentialité',
              enfants: [
                ListTile(
                  leading: Icon(
                    Icons.privacy_tip_outlined,
                    color: colorScheme.primary,
                  ),
                  title: const Text('Politique de confidentialité'),
                  subtitle: const Text('Consultez nos engagements'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: _afficherPolitiqueConfidentialite,
                ),
              ],
            ),
            _SectionCarte(
              titre: 'Version de l\'application',
              enfants: [
                ListTile(
                  leading: Icon(
                    Icons.smartphone_outlined,
                    color: colorScheme.primary,
                  ),
                  title: const Text('Version'),
                  subtitle: Text(etat.controleur.versionApplication),
                ),
              ],
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _reinitialiserPreferences,
              icon: const Icon(Icons.restore_outlined),
              label: const Text('Réinitialiser les préférences'),
              style: OutlinedButton.styleFrom(
                foregroundColor: colorScheme.error,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ],
        );

        if (contraintes.maxWidth > 720) {
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: contenu,
            ),
          );
        }

        return contenu;
      },
    );
  }
}

class _SectionCarte extends StatelessWidget {
  const _SectionCarte({
    required this.titre,
    required this.enfants,
  });

  final String titre;
  final List<Widget> enfants;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              titre,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Card(
            margin: EdgeInsets.zero,
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: _separerEnfants(enfants),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _separerEnfants(List<Widget> widgets) {
    if (widgets.length <= 1) {
      return widgets;
    }

    final resultat = <Widget>[];
    for (var index = 0; index < widgets.length; index++) {
      resultat.add(widgets[index]);
      if (index < widgets.length - 1) {
        resultat.add(const Divider(height: 1));
      }
    }
    return resultat;
  }
}
