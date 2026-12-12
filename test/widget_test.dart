import 'package:flutter_test/flutter_test.dart';
import 'package:pokemonapi/main.dart';

void main() {
  testWidgets('DigimonApp renders search, counter and theme toggle',
      (WidgetTester tester) async {
    await tester.pumpWidget(const DigimonApp());

    expect(find.text('Lista de Digimon'), findsOneWidget);
    expect(find.byTooltip('Actualizar'), findsOneWidget);
    expect(find.byTooltip('Tema oscuro'), findsOneWidget);
    expect(find.text('Buscar por nombre o ID...'), findsOneWidget);
    expect(find.textContaining('Mostrados:'), findsOneWidget);
  });
}