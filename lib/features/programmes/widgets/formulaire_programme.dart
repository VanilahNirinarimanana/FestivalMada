import 'package:flutter/material.dart';

import 'package:festivalmada/shared/models/programme.dart';
import 'package:festivalmada/features/programmes/widgets/utilitaires_programme.dart';

class DonneesFormulaireProgramme {
  const DonneesFormulaireProgramme({
    required this.titre,
    required this.description,
    required this.heureDebut,
    required this.heureFin,
  });

  final String titre;
  final String description;
  final DateTime heureDebut;
  final DateTime heureFin;
}

class FormulaireProgramme extends StatefulWidget {
  const FormulaireProgramme({
    super.key,
    required this.onSoumettre,
    this.programmeInitial,
    this.chargement = false,
    this.libelleBouton = 'Enregistrer',
  });

  final Programme? programmeInitial;
  final bool chargement;
  final String libelleBouton;
  final Future<void> Function(DonneesFormulaireProgramme donnees) onSoumettre;

  @override
  State<FormulaireProgramme> createState() => _FormulaireProgrammeState();
}

class _FormulaireProgrammeState extends State<FormulaireProgramme> {
  final _cleFormulaire = GlobalKey<FormState>();
  late final TextEditingController _controleurTitre;
  late final TextEditingController _controleurDescription;
  late DateTime _heureDebut;
  late DateTime _heureFin;

  @override
  void initState() {
    super.initState();
    final initial = widget.programmeInitial;
    _controleurTitre = TextEditingController(text: initial?.titre ?? '');
    _controleurDescription =
        TextEditingController(text: initial?.description ?? '');
    _heureDebut = initial?.heureDebut ?? DateTime.now();
    _heureFin = initial?.heureFin ??
        DateTime.now().add(const Duration(hours: 1));
  }

  @override
  void dispose() {
    _controleurTitre.dispose();
    _controleurDescription.dispose();
    super.dispose();
  }

  Future<void> _selectionnerDateHeure({required bool estDebut}) async {
    final dateCourante = estDebut ? _heureDebut : _heureFin;

    final date = await showDatePicker(
      context: context,
      initialDate: dateCourante,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      helpText: estDebut ? 'Date de début' : 'Date de fin',
    );

    if (date == null || !mounted) {
      return;
    }

    final heure = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(dateCourante),
      helpText: estDebut ? 'Heure de début' : 'Heure de fin',
    );

    if (heure == null || !mounted) {
      return;
    }

    final dateHeure = DateTime(
      date.year,
      date.month,
      date.day,
      heure.hour,
      heure.minute,
    );

    setState(() {
      if (estDebut) {
        _heureDebut = dateHeure;
        if (!_heureFin.isAfter(_heureDebut)) {
          _heureFin = _heureDebut.add(const Duration(hours: 1));
        }
      } else {
        _heureFin = dateHeure;
      }
    });
  }

  Future<void> _soumettre() async {
    if (!_cleFormulaire.currentState!.validate()) {
      return;
    }

    if (!_heureFin.isAfter(_heureDebut)) {
      _afficherErreur(
        'L\'heure de fin doit être postérieure à l\'heure de début.',
      );
      return;
    }

    FocusScope.of(context).unfocus();
    await widget.onSoumettre(
      DonneesFormulaireProgramme(
        titre: _controleurTitre.text.trim(),
        description: _controleurDescription.text.trim(),
        heureDebut: _heureDebut,
        heureFin: _heureFin,
      ),
    );
  }

  void _afficherErreur(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Form(
      key: _cleFormulaire,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          TextFormField(
            controller: _controleurTitre,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Titre de l\'activité',
              prefixIcon: Icon(Icons.event_outlined),
            ),
            validator: (valeur) {
              if (valeur == null || valeur.trim().isEmpty) {
                return 'Le titre est obligatoire.';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _controleurDescription,
            textInputAction: TextInputAction.next,
            minLines: 3,
            maxLines: 5,
            decoration: const InputDecoration(
              labelText: 'Description (optionnel)',
              alignLabelWithHint: true,
              prefixIcon: Icon(Icons.description_outlined),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Horaires',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _BoutonDateHeure(
                  etiquette: 'Début',
                  dateHeure: _heureDebut,
                  onPressed: () => _selectionnerDateHeure(estDebut: true),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _BoutonDateHeure(
                  etiquette: 'Fin',
                  dateHeure: _heureFin,
                  onPressed: () => _selectionnerDateHeure(estDebut: false),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Durée : ${UtilitairesProgramme.formaterDuree(_heureDebut, _heureFin)}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 28),
          FilledButton(
            onPressed: widget.chargement ? null : _soumettre,
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: widget.chargement
                ? const SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(widget.libelleBouton),
          ),
        ],
      ),
    );
  }
}

class _BoutonDateHeure extends StatelessWidget {
  const _BoutonDateHeure({
    required this.etiquette,
    required this.dateHeure,
    required this.onPressed,
  });

  final String etiquette;
  final DateTime dateHeure;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        alignment: Alignment.centerLeft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            etiquette,
            style: Theme.of(context).textTheme.labelSmall,
          ),
          const SizedBox(height: 4),
          Text(
            UtilitairesProgramme.formaterDate(dateHeure),
            style: Theme.of(context).textTheme.bodySmall,
          ),
          Text(
            UtilitairesProgramme.formaterHeure(dateHeure),
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}
