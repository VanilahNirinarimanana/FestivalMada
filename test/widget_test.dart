import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:festivalmada/main.dart';
import 'package:festivalmada/shared/database/service_base_donnees.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    await ServiceBaseDonnees.instance.initialiser();
  });

  testWidgets('Affiche la page d\'accueil', (WidgetTester tester) async {
    await tester.pumpWidget(const ApplicationFestivalMada());
    await tester.pump();

    for (var i = 0; i < 50; i++) {
      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pump();
      if (find.byType(TextField).evaluate().isNotEmpty) {
        break;
      }
    }

    expect(find.text('FestivalMada'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
  });
}
