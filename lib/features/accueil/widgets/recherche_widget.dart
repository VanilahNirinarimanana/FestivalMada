import 'package:flutter/material.dart';

class RechercheWidget extends StatefulWidget {
  const RechercheWidget({
    super.key,
    required this.controleur,
    this.onChanged,
    this.onSubmitted,
  });

  final TextEditingController controleur;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  State<RechercheWidget> createState() => _RechercheWidgetState();
}

class _RechercheWidgetState extends State<RechercheWidget> {
  @override
  void initState() {
    super.initState();
    widget.controleur.addListener(_rafraichir);
  }

  @override
  void dispose() {
    widget.controleur.removeListener(_rafraichir);
    super.dispose();
  }

  void _rafraichir() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Material(
      elevation: 1,
      shadowColor: colorScheme.shadow.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(16),
      color: colorScheme.surface,
      child: TextField(
        controller: widget.controleur,
        onChanged: widget.onChanged,
        onSubmitted: widget.onSubmitted,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: 'Rechercher par nom, lieu, région…',
          prefixIcon: Icon(
            Icons.search_rounded,
            color: colorScheme.onSurfaceVariant,
          ),
          suffixIcon: widget.controleur.text.isNotEmpty
              ? IconButton(
                  onPressed: () {
                    widget.controleur.clear();
                    widget.onChanged?.call('');
                  },
                  icon: Icon(
                    Icons.close_rounded,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  tooltip: 'Effacer',
                )
              : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: colorScheme.surface,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
        ),
      ),
    );
  }
}
