import 'package:flutter_test/flutter_test.dart';

import 'package:festivalmada/main.dart';

void main() {
  testWidgets('Affiche la page d\'accueil', (WidgetTester tester) async {
    await tester.pumpWidget(const ApplicationFestivalMada());
    await tester.pumpAndSettle();

    expect(find.text('FestivalMada'), findsOneWidget);
    expect(find.text('Rechercher un festival...'), findsOneWidget);
  });
}
