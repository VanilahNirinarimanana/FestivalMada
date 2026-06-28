import 'package:festivalmada/shared/database/migrations.dart';
import 'package:festivalmada/shared/database/service_base_donnees.dart';

class ServiceDonneesReference {
  ServiceDonneesReference._();

  static Future<void> garantirDonneesPresentes() async {
    await Migrations.insererDonneesReferencesSiAbsentes(
      ServiceBaseDonnees.instance.baseDonnees,
    );
  }
}
