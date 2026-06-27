import 'package:festivalmada/features/accueil/services/donnees_accueil.dart';
import 'package:festivalmada/features/accueil/services/service_accueil.dart';

class ControleurAccueil {
  ControleurAccueil({ServiceAccueil? serviceAccueil})
      : _serviceAccueil = serviceAccueil ?? ServiceAccueil();

  final ServiceAccueil _serviceAccueil;

  Future<DonneesAccueil> chargerAccueil({
    String? terme,
    int? idCategorie,
  }) {
    return _serviceAccueil.chargerAccueil(
      terme: terme,
      idCategorie: idCategorie,
    );
  }
}
