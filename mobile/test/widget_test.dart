import 'package:fellah_mobile/shared/widgets/app_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders Fellah logo', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: AppLogo())));
    expect(find.text('FELLah'), findsOneWidget);
    expect(find.byIcon(Icons.eco), findsOneWidget);
  });
}
