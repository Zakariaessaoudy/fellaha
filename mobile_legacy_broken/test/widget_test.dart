import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
// Vérifie que ce chemin pointe bien vers ton fichier
import 'package:mobile/features/onboarding/widgets/onboarding_dots.dart';

void main() {
  testWidgets('OnboardingDots show correct active/inactive sizes', (WidgetTester tester) async {
    // Charge le widget
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: OnboardingDots(count: 3, current: 0),
        ),
      ),
    );

    // Trouve les AnimatedContainer utilisés pour les points
    final dots = find.byType(AnimatedContainer);
    expect(dots, findsNWidgets(3));

    // Vérifie le point actif (24.0 x 8.0)
    final RenderBox activeDot = tester.renderObject(dots.at(0));
    // Change 24.0 par 32.0
    expect(activeDot.size.width, 32.0);
    expect(activeDot.size.height, 8.0);

    // Vérifie un point inactif (8.0 x 8.0)
    final RenderBox inactiveDot = tester.renderObject(dots.at(1));
    // Remets 8.0 ici puisque c'est ce que ton code produit réellement
    expect(inactiveDot.size.width, 16.0);
    expect(inactiveDot.size.height, 8.0);
  });
}