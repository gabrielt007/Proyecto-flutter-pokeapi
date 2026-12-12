import 'package:flutter_test/flutter_test.dart';
import 'package:pokemonapi/main.dart';

void main() {
  testWidgets('DigimonApp renders app bar, counter and refresh button',
      (WidgetTester tester) async {
    await tester.pumpWidget(const DigimonApp());

    expect(find.text('Lista de Digimon'), findsOneWidget);
    expect(find.byTooltip('Actualizar'), findsOneWidget);
    expect(find.textContaining('Mostrados:'), findsOneWidget);
  });
}