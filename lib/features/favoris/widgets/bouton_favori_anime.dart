import 'package:flutter/material.dart';

import 'package:festivalmada/features/favoris/controllers/controleur_favori.dart';
import 'package:festivalmada/shared/utils/messages_flottants.dart';
import 'package:festivalmada/shared/widgets/indicateur_chargement.dart';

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
  bool _appuye = false;

  @override
  void initState() {
    super.initState();
    _estFavori = widget.estFavoriInitial;
    _chargement = widget.chargementInitial;

    _controleurAnimation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    );
    _echelle = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.4), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 1.4, end: 1.0), weight: 60),
    ]).animate(
      CurvedAnimation(
        parent: _controleurAnimation,
        curve: Curves.elasticOut,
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
        MessagesFlottants.afficherErreur(
          context,
          erreur.message ?? 'Action impossible.',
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
      icone = const IndicateurChargement.compact();
    } else {
      icone = AnimatedSwitcher(
        duration: const Duration(milliseconds: 260),
        switchInCurve: Curves.easeOutBack,
        switchOutCurve: Curves.easeIn,
        transitionBuilder: (child, animation) {
          return ScaleTransition(
            scale: animation,
            child: FadeTransition(opacity: animation, child: child),
          );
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
      child: AnimatedScale(
        scale: _appuye ? 0.9 : 1,
        duration: const Duration(milliseconds: 100),
        child: Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            customBorder: const CircleBorder(),
            onHighlightChanged: (valeur) {
              setState(() => _appuye = valeur);
            },
            onTap: _chargement ? null : _basculerFavori,
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Tooltip(
                message: _estFavori
                    ? 'Retirer des favoris'
                    : 'Ajouter aux favoris',
                child: icone,
              ),
            ),
          ),
        ),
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
