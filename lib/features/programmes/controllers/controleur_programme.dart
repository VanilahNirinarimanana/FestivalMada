import 'package:festivalmada/shared/models/programme.dart';
import 'package:festivalmada/features/programmes/services/service_programme.dart';

class ControleurProgramme {
  ControleurProgramme({ServiceProgramme? serviceProgramme})
      : _serviceProgramme = serviceProgramme ?? ServiceProgramme();

  final ServiceProgramme _serviceProgramme;

  Future<Programme> ajouter(Programme programme, int idUtilisateurCourant) {
    return _serviceProgramme.ajouter(programme, idUtilisateurCourant);
  }

  Future<Programme> modifier(Programme programme, int idUtilisateurCourant) {
    return _serviceProgramme.modifier(programme, idUtilisateurCourant);
  }

  Future<void> supprimer(int id, int idUtilisateurCourant) {
    return _serviceProgramme.supprimer(id, idUtilisateurCourant);
  }

  Future<Programme?> obtenirParId(int id) {
    return _serviceProgramme.obtenirParId(id);
  }

  Future<List<Programme>> obtenirTous() {
    return _serviceProgramme.obtenirTous();
  }

  Future<List<Programme>> obtenirParFestival(int idFestival) {
    return _serviceProgramme.obtenirParFestival(idFestival);
  }
}
