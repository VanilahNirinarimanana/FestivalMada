import 'package:flutter/material.dart';

import 'package:festivalmada/shared/models/categorie.dart';
import 'package:festivalmada/shared/models/festival.dart';
import 'package:festivalmada/shared/models/region.dart';
import 'package:festivalmada/shared/utils/formatage_dates.dart';
import 'package:festivalmada/shared/utils/messages_flottants.dart';
import 'package:festivalmada/shared/widgets/bouton_selection_date.dart';
import 'package:festivalmada/shared/widgets/champ_image_local.dart';
import 'package:festivalmada/shared/widgets/etat_reference_manquante.dart';
import 'package:festivalmada/shared/widgets/indicateur_chargement.dart';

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
    this.onRechargerReferences,
  });

  final List<Region> regions;
  final List<Categorie> categories;
  final Festival? festivalInitial;
  final bool chargement;
  final String libelleBouton;
  final Future<void> Function(DonneesFormulaireFestival donnees) onSoumettre;
  final Future<void> Function()? onRechargerReferences;

  @override
  State<FormulaireFestival> createState() => _FormulaireFestivalState();
}

class _FormulaireFestivalState extends State<FormulaireFestival> {
  final _cleFormulaire = GlobalKey<FormState>();
  late final TextEditingController _controleurNom;
  late final TextEditingController _controleurDescription;
  late final TextEditingController _controleurLieu;
  late DateTime _dateDebut;
  late DateTime _dateFin;
  int? _idRegion;
  int? _idCategorie;
  String? _cheminImage;

  @override
  void initState() {
    super.initState();
    final initial = widget.festivalInitial;
    _controleurNom = TextEditingController(text: initial?.nom ?? '');
    _controleurDescription =
        TextEditingController(text: initial?.description ?? '');
    _controleurLieu = TextEditingController(text: initial?.lieu ?? '');
    _cheminImage = initial?.image;
    _dateDebut = initial?.dateDebut ?? DateTime.now();
    _dateFin = initial?.dateFin ?? DateTime.now().add(const Duration(days: 1));
    _initialiserSelections(initial);
  }

  void _initialiserSelections(Festival? initial) {
    final regionsDisponibles =
        widget.regions.where((region) => region.id != null).toList();
    final categoriesDisponibles =
        widget.categories.where((categorie) => categorie.id != null).toList();

    _idRegion = initial?.idRegion ??
        (regionsDisponibles.isNotEmpty ? regionsDisponibles.first.id : null);
    _idCategorie = initial?.idCategorie ??
        (categoriesDisponibles.isNotEmpty ? categoriesDisponibles.first.id : null);
  }

  @override
  void dispose() {
    _controleurNom.dispose();
    _controleurDescription.dispose();
    _controleurLieu.dispose();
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
        image: _cheminImage,
      ),
    );
  }

  void _afficherErreur(String message) {
    MessagesFlottants.afficherErreur(context, message);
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
        onReessayer: widget.onRechargerReferences,
      );
    }

    return Form(
      key: _cleFormulaire,
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          16,
          8,
          16,
          32 + MediaQuery.viewInsetsOf(context).bottom,
        ),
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
          const SizedBox(height: 20),
          ChampImageLocal(
            etiquette: 'Image du festival (optionnel)',
            cheminActuel: _cheminImage,
            desactive: widget.chargement,
            onCheminModifie: (chemin) => setState(() => _cheminImage = chemin),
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
                child: BoutonSelectionDate(
                  etiquette: 'Début',
                  valeurPrincipale: FormatageDates.formaterDate(_dateDebut),
                  onPressed: () => _selectionnerDate(estDebut: true),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: BoutonSelectionDate(
                  etiquette: 'Fin',
                  valeurPrincipale: FormatageDates.formaterDate(_dateFin),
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
                ? const IndicateurChargement.compact()
                : Text(widget.libelleBouton),
          ),
        ],
      ),
    );
  }
}
