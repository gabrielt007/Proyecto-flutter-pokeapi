import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokemonapi/widgets/digimon_loading_indicator.dart';

void main() {
  testWidgets('shows the Digimon loading indicator and message', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: DigimonLoadingIndicator(
            message: 'Sincronizando con Digi-API...',
          ),
        ),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byIcon(Icons.bolt), findsOneWidget);
    expect(find.text('Sincronizando con Digi-API...'), findsOneWidget);
  });
}
