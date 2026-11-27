
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';

import 'package:mfp_fonction_publique_app/main.dart';

void main() {
  testWidgets('L’application démarre correctement',
      (WidgetTester tester) async {
    // Construire et afficher l'application.
    await tester.pumpWidget(const FonctionPubliqueApp());

    // Vérifier que l'application est bien affichée.
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
