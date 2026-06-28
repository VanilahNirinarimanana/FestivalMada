import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:festivalmada/features/authentification/services/etat_authentification.dart';
import 'package:festivalmada/shared/config/application_routes.dart';
import 'package:festivalmada/shared/widgets/logo_application.dart';

class EcranDemarrage extends StatefulWidget {
  const EcranDemarrage({
    super.key,
    required this.etatAuthentification,
  });

  final EtatAuthentification etatAuthentification;

  @override
  State<EcranDemarrage> createState() => _EcranDemarrageState();
}

class _EcranDemarrageState extends State<EcranDemarrage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controleurAnimation;
  late final Animation<double> _animationEchelle;
  late final Animation<double> _animationOpacite;

  @override
  void initState() {
    super.initState();
    _controleurAnimation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _animationEchelle = CurvedAnimation(
      parent: _controleurAnimation,
      curve: Curves.easeOutBack,
    );
    _animationOpacite = CurvedAnimation(
      parent: _controleurAnimation,
      curve: Curves.easeIn,
    );
    _controleurAnimation.forward();
    _naviguerApresDelai();
  }

  Future<void> _naviguerApresDelai() async {
    await Future<void>.delayed(const Duration(milliseconds: 2200));
    if (!mounted) {
      return;
    }

    final destination = widget.etatAuthentification.connecte
        ? ApplicationRoutes.accueil
        : ApplicationRoutes.connexion;
    context.go(destination);
  }

  @override
  void dispose() {
    _controleurAnimation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              colorScheme.primary.withValues(alpha: 0.08),
              colorScheme.surface,
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: FadeTransition(
              opacity: _animationOpacite,
              child: ScaleTransition(
                scale: _animationEchelle,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const LogoApplication(taille: 128, coinsArrondis: 28),
                    const SizedBox(height: 28),
                    Text(
                      'FestivalMada',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.primary,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Les festivals malgaches à portée de main',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 40),
                    SizedBox(
                      width: 28,
                      height: 28,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: colorScheme.primary.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
