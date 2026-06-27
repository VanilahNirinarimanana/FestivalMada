import 'package:flutter/material.dart';

import 'package:festivalmada/shared/models/region.dart';

class FiltreRegionFestival extends StatelessWidget {
  const FiltreRegionFestival({
    super.key,
    required this.regions,
    required this.idRegionSelectionnee,
    required this.onSelectionChanged,
  });

  final List<Region> regions;
  final int? idRegionSelectionnee;
  final ValueChanged<int?> onSelectionChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Région',
          style: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<int?>(
          key: ValueKey(idRegionSelectionnee),
          initialValue: idRegionSelectionnee,
          isExpanded: true,
          decoration: const InputDecoration(
            labelText: 'Filtrer par région',
            prefixIcon: Icon(Icons.map_outlined),
          ),
          items: [
            const DropdownMenuItem<int?>(
              value: null,
              child: Text('Toutes les régions'),
            ),
            ...regions.where((region) => region.id != null).map(
                  (region) => DropdownMenuItem<int?>(
                    value: region.id,
                    child: Text(region.nom),
                  ),
                ),
          ],
          onChanged: onSelectionChanged,
        ),
      ],
    );
  }
}
