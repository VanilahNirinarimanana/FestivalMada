import 'package:flutter_test/flutter_test.dart';

import 'package:festivalmada/main.dart';

void main() {
  testWidgets('Affiche le message d\'accueil', (WidgetTester tester) async {
    await tester.pumpWidget(const ApplicationFestivalMada());

    expect(find.text('FestivalMada'), findsOneWidget);
    expect(find.text('Version 1.0'), findsOneWidget);
    expect(find.text('Projet initialisé avec succès'), findsOneWidget);
  });
}
