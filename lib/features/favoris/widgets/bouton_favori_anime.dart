import 'package:flutter/material.dart';

import 'package:festivalmada/features/favoris/controllers/controleur_favori.dart';

class BoutonFavoriAnime extends StatefulWidget {
  const BoutonFavoriAnime({
    super.key,
    required this.idFestival,
    required this.idUtilisateur,
    this.estFavoriInitial = false,
    this.chargementInitial = false,
    this.afficherFond = true,
    this.onChanged,
  });

  final int idFestival;
  final int idUtilisateur;
  final bool estFavoriInitial;
  final bool chargementInitial;
  final bool afficherFond;
  final ValueChanged<bool>? onChanged;

  @override
  State<BoutonFavoriAnime> createState() => _BoutonFavoriAnimeState();
}

class _BoutonFavoriAnimeState extends State<BoutonFavoriAnime>
    with SingleTickerProviderStateMixin {
  final ControleurFavori _controleurFavori = ControleurFavori();

  late final AnimationController _controleurAnimation;
  late final Animation<double> _echelle;

  late bool _estFavori;
  bool _chargement = false;

  @override
  void initState() {
    super.initState();
    _estFavori = widget.estFavoriInitial;
    _chargement = widget.chargementInitial;

    _controleurAnimation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
    _echelle = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.35), weight: 45),
      TweenSequenceItem(tween: Tween(begin: 1.35, end: 1.0), weight: 55),
    ]).animate(
      CurvedAnimation(
        parent: _controleurAnimation,
        curve: Curves.easeOutBack,
      ),
    );
  }

  @override
  void didUpdateWidget(covariant BoutonFavoriAnime oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.estFavoriInitial != widget.estFavoriInitial &&
        !widget.chargementInitial) {
      _estFavori = widget.estFavoriInitial;
    }
    if (oldWidget.chargementInitial && !widget.chargementInitial) {
      _chargement = false;
    }
  }

  @override
  void dispose() {
    _controleurAnimation.dispose();
    super.dispose();
  }

  Future<void> _basculerFavori() async {
    if (_chargement) {
      return;
    }

    setState(() => _chargement = true);

    try {
      if (_estFavori) {
        await _controleurFavori.retirerFavori(
          idUtilisateur: widget.idUtilisateur,
          idFestival: widget.idFestival,
        );
      } else {
        await _controleurFavori.ajouterFavori(
          idUtilisateur: widget.idUtilisateur,
          idFestival: widget.idFestival,
        );
      }

      if (!mounted) {
        return;
      }

      setState(() => _estFavori = !_estFavori);
      await _controleurAnimation.forward(from: 0);
      widget.onChanged?.call(_estFavori);
    } on ArgumentError catch (erreur) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(erreur.message ?? 'Action impossible.')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _chargement = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final couleurActive = colorScheme.error;
    final couleurInactive = colorScheme.onSurfaceVariant;

    Widget icone;
    if (_chargement) {
      icone = SizedBox(
        width: 22,
        height: 22,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: _estFavori ? couleurActive : couleurInactive,
        ),
      );
    } else {
      icone = AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        transitionBuilder: (child, animation) {
          return ScaleTransition(scale: animation, child: child);
        },
        child: Icon(
          _estFavori ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          key: ValueKey(_estFavori),
          color: _estFavori ? couleurActive : couleurInactive,
        ),
      );
    }

    final bouton = ScaleTransition(
      scale: _echelle,
      child: IconButton(
        onPressed: _chargement ? null : _basculerFavori,
        tooltip: _estFavori ? 'Retirer des favoris' : 'Ajouter aux favoris',
        icon: icone,
      ),
    );

    if (!widget.afficherFond) {
      return bouton;
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.65),
        shape: BoxShape.circle,
      ),
      child: bouton,
    );
  }
}
