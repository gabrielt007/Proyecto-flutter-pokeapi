import 'package:flutter_test/flutter_test.dart';
import 'package:pokemonapi/main.dart';
import 'package:pokemonapi/models/digimon.dart';
import 'package:pokemonapi/providers/digimon_provider.dart';

void main() {
  group('Digimon model unit tests', () {
    test('fromJson parses id, name and fallback image correctly', () {
      final Digimon digimon = Digimon.fromJson(<String, dynamic>{
        'id': 1,
        'name': 'koromon',
        'images': >[
          <String, dynamic>{'href': 'https://example.com/koromon.png'},
        ],
      });

      expect(digimon.id, 1);
      expect(digimon.name, 'koromon');
      expect(digimon.formattedName, 'Koromon');
      expect(digimon.imageUrl, 'https://example.com/koromon.png');
    });
  });

  group('DigimonProvider unit tests', () {
    test('filters items by query and favorites', () {
      final DigimonProvider provider = DigimonProvider();
      const List<Digimon> sample = <Digimon>[
        Digimon(id: 1, name: 'koromon'),
        Digimon(id: 2, name: 'agumon'),
      ];

      provider.toggleFavorite(2);
      expect(provider.favoritesCount, 1);
      expect(provider.isFavorite(2), isTrue);

      provider.updateSearchQuery('agu');
      expect(provider.filterItems(sample).length, 1);
      expect(provider.filterItems(sample).first.id, 2);

      provider.dispose();
    });
  });

  testWidgets('DigimonApp renders main controls', (WidgetTester tester) async {
    await tester.pumpWidget(const DigimonApp());

    expect(find.text('Lista de Digimon'), findsOneWidget);
    expect(find.byTooltip('Actualizar'), findsOneWidget);
    expect(find.text('Buscar por nombre o ID...'), findsOneWidget);
    expect(find.textContaining('Mostrados:'), findsOneWidget);
  });
}