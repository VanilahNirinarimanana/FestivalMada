import 'package:flutter/material.dart';

import 'package:festivalmada/features/festivals/views/festival_list_view.dart';
import 'package:festivalmada/main.dart';

class EcranFestivals extends StatelessWidget {
  const EcranFestivals({super.key});

  @override
  Widget build(BuildContext context) {
    return FestivalListView(
      etatAuthentification: etatAuthentificationApplication,
    );
  }
}
