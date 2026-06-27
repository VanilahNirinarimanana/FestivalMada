import 'package:flutter/material.dart';

import 'package:festivalmada/shared/models/categorie.dart';
import 'package:festivalmada/shared/models/festival.dart';
import 'package:festivalmada/shared/models/region.dart';
import 'package:festivalmada/features/festivals/widgets/utilitaires_festival.dart';

class DonneesFormulaireFestival {
  const DonneesFormulaireFestival({
    required this.nom,
    required this.description,
    required this.lieu,
    required this.dateDebut,
    required this.dateFin,
    required this.idRegion,
    required this.idCategorie,
    this.image,
  });

  final String nom;
  final String description;
  final String lieu;
  final DateTime dateDebut;
  final DateTime dateFin;
  final int idRegion;
  final int idCategorie;
  final String? image;
}

class FormulaireFestival extends StatefulWidget {
  const FormulaireFestival({
    super.key,
    required this.regions,
    required this.categories,
    required this.onSoumettre,
    this.festivalInitial,
    this.chargement = false,
    this.libelleBouton = 'Enregistrer',
  });

  final List<Region> regions;
  final List<Categorie> categories;
  final Festival? festivalInitial;
  final bool chargement;
  final String libelleBouton;
  final Future<void> Function(DonneesFormulaireFestival donnees) onSoumettre;

  @override
  State<FormulaireFestival> createState() => _FormulaireFestivalState();
}

class _FormulaireFestivalState extends State<FormulaireFestival> {
  final _cleFormulaire = GlobalKey<FormState>();
  late final TextEditingController _controleurNom;
  late final TextEditingController _controleurDescription;
  late final TextEditingController _controleurLieu;
  late final TextEditingController _controleurImage;
  late DateTime _dateDebut;
  late DateTime _dateFin;
  int? _idRegion;
  int? _idCategorie;

  @override
  void initState() {
    super.initState();
    final initial = widget.festivalInitial;
    _controleurNom = TextEditingController(text: initial?.nom ?? '');
    _controleurDescription =
        TextEditingController(text: initial?.description ?? '');
    _controleurLieu = TextEditingController(text: initial?.lieu ?? '');
    _controleurImage = TextEditingController(text: initial?.image ?? '');
    _dateDebut = initial?.dateDebut ?? DateTime.now();
    _dateFin = initial?.dateFin ?? DateTime.now().add(const Duration(days: 1));
    _idRegion = initial?.idRegion;
    _idCategorie = initial?.idCategorie;
  }

  @override
  void dispose() {
    _controleurNom.dispose();
    _controleurDescription.dispose();
    _controleurLieu.dispose();
    _controleurImage.dispose();
    super.dispose();
  }

  Future<void> _selectionnerDate({
    required bool estDebut,
  }) async {
    final dateCourante = estDebut ? _dateDebut : _dateFin;
    final date = await showDatePicker(
      context: context,
      initialDate: dateCourante,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      helpText: estDebut
          ? 'Date de début'
          : 'Date de fin',
    );

    if (date == null || !mounted) {
      return;
    }

    setState(() {
      if (estDebut) {
        _dateDebut = date;
        if (_dateFin.isBefore(_dateDebut)) {
          _dateFin = _dateDebut;
        }
      } else {
        _dateFin = date;
      }
    });
  }

  Future<void> _soumettre() async {
    if (!_cleFormulaire.currentState!.validate()) {
      return;
    }

    if (_idRegion == null) {
      _afficherErreur('Veuillez sélectionner une région.');
      return;
    }

    if (_idCategorie == null) {
      _afficherErreur('Veuillez sélectionner une catégorie.');
      return;
    }

    if (_dateFin.isBefore(_dateDebut)) {
      _afficherErreur(
        'La date de fin doit être postérieure ou égale à la date de début.',
      );
      return;
    }

    FocusScope.of(context).unfocus();
    await widget.onSoumettre(
      DonneesFormulaireFestival(
        nom: _controleurNom.text.trim(),
        description: _controleurDescription.text.trim(),
        lieu: _controleurLieu.text.trim(),
        dateDebut: _dateDebut,
        dateFin: _dateFin,
        idRegion: _idRegion!,
        idCategorie: _idCategorie!,
        image: _controleurImage.text.trim().isEmpty
            ? null
            : _controleurImage.text.trim(),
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
    final regionsDisponibles =
        widget.regions.where((region) => region.id != null).toList();
    final categoriesDisponibles =
        widget.categories.where((categorie) => categorie.id != null).toList();

    if (regionsDisponibles.isEmpty || categoriesDisponibles.isEmpty) {
      return EtatReferenceManquante(
        regionsVides: regionsDisponibles.isEmpty,
        categoriesVides: categoriesDisponibles.isEmpty,
      );
    }

    return Form(
      key: _cleFormulaire,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          TextFormField(
            controller: _controleurNom,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Nom du festival',
              prefixIcon: Icon(Icons.celebration_outlined),
            ),
            validator: (valeur) {
              if (valeur == null || valeur.trim().isEmpty) {
                return 'Le nom est obligatoire.';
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
              labelText: 'Description',
              alignLabelWithHint: true,
              prefixIcon: Icon(Icons.description_outlined),
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _controleurLieu,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Lieu',
              prefixIcon: Icon(Icons.place_outlined),
            ),
            validator: (valeur) {
              if (valeur == null || valeur.trim().isEmpty) {
                return 'Le lieu est obligatoire.';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _controleurImage,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'URL de l\'image (optionnel)',
              prefixIcon: Icon(Icons.image_outlined),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Dates',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _BoutonDate(
                  etiquette: 'Début',
                  date: _dateDebut,
                  onPressed: () => _selectionnerDate(estDebut: true),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _BoutonDate(
                  etiquette: 'Fin',
                  date: _dateFin,
                  onPressed: () => _selectionnerDate(estDebut: false),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          DropdownButtonFormField<int>(
            initialValue: _idRegion,
            decoration: const InputDecoration(
              labelText: 'Région',
              prefixIcon: Icon(Icons.map_outlined),
            ),
            items: regionsDisponibles
                .map(
                  (region) => DropdownMenuItem<int>(
                    value: region.id,
                    child: Text(region.nom),
                  ),
                )
                .toList(),
            onChanged: widget.chargement
                ? null
                : (valeur) => setState(() => _idRegion = valeur),
            validator: (valeur) {
              if (valeur == null) {
                return 'La région est obligatoire.';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<int>(
            initialValue: _idCategorie,
            decoration: const InputDecoration(
              labelText: 'Catégorie',
              prefixIcon: Icon(Icons.category_outlined),
            ),
            items: categoriesDisponibles
                .map(
                  (categorie) => DropdownMenuItem<int>(
                    value: categorie.id,
                    child: Text(categorie.nom),
                  ),
                )
                .toList(),
            onChanged: widget.chargement
                ? null
                : (valeur) => setState(() => _idCategorie = valeur),
            validator: (valeur) {
              if (valeur == null) {
                return 'La catégorie est obligatoire.';
              }
              return null;
            },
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

class _BoutonDate extends StatelessWidget {
  const _BoutonDate({
    required this.etiquette,
    required this.date,
    required this.onPressed,
  });

  final String etiquette;
  final DateTime date;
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
            UtilitairesFestival.formaterDate(date),
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}

class EtatReferenceManquante extends StatelessWidget {
  const EtatReferenceManquante({
    super.key,
    required this.regionsVides,
    required this.categoriesVides,
  });

  final bool regionsVides;
  final bool categoriesVides;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final messages = <String>[];
    if (regionsVides) {
      messages.add('Aucune région enregistrée.');
    }
    if (categoriesVides) {
      messages.add('Aucune catégorie enregistrée.');
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.info_outline_rounded,
              size: 48,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              'Données de référence manquantes',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              messages.join('\n'),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
