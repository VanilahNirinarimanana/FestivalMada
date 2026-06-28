import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:festivalmada/features/authentification/services/etat_authentification.dart';
import 'package:festivalmada/features/notifications/services/etat_notifications.dart';
import 'package:festivalmada/features/parametres/services/etat_parametres.dart';
import 'package:festivalmada/main.dart';
import 'package:festivalmada/shared/database/service_base_donnees.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    await ServiceBaseDonnees.instance.initialiser();
  });

  setUp(() async {
    etatAuthentificationApplication = EtatAuthentification();
    await etatAuthentificationApplication.initialiser();

    etatParametresApplication = EtatParametres();
    await etatParametresApplication.initialiser();

    etatNotificationsApplication = EtatNotifications();
  });

  testWidgets('Affiche la page de connexion', (WidgetTester tester) async {
    await tester.pumpWidget(const ApplicationFestivalMada());
    await tester.pumpAndSettle();

    expect(find.text('Connexion'), findsOneWidget);
    expect(find.text('Se connecter'), findsOneWidget);
  });
}
