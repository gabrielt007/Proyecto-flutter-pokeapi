import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
<<<<<<< Updated upstream
import 'package:pokemonapi/widgets/digimon_loading_indicator.dart';
=======
>>>>>>> Stashed changes

typedef DigimonItem = Map<String, dynamic>;

void main() {
  runApp(const DigimonApp());
}

class DigimonApp extends StatelessWidget {
  const DigimonApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Digimon API',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFF6B00),
        ),
        useMaterial3: true,
      ),
      home: const DigimonList(),
    );
  }
}

class DigimonList extends StatefulWidget {
  const DigimonList({super.key});

  @override
  State<DigimonList> createState() => _DigimonListState();
}

class _DigimonListState extends State<DigimonList> {
<<<<<<< Updated upstream
  static const int _pageSize = 30;
=======
  static const int _pageSize = 50;
>>>>>>> Stashed changes
  int? _totalPages;

  late final PagingController<int, DigimonItem> _pagingController =
      PagingController<int, DigimonItem>(
    getNextPageKey: (state) {
      if (state.lastPageIsEmpty) {
        return null;
      }

      final int nextPage = state.nextIntPageKey;
      if (_totalPages != null && nextPage >= _totalPages!) {
        return null;
      }

      return nextPage;
    },
    fetchPage: _fetchDigimonPage,
  );

  Future<List<DigimonItem>> _fetchDigimonPage(int pageKey) async {
    final url = Uri.parse(
      'https://digi-api.com/api/v1/digimon?page=$pageKey&pageSize=$_pageSize',
    );

    try {
      final response = await http.get(url);

      if (response.statusCode != 200) {
        throw Exception('Error al cargar los Digimon.');
      }

      final Map<String, dynamic> data =
          jsonDecode(response.body) as Map<String, dynamic>;

      final Map<String, dynamic>? pageable =
          data['pageable'] as Map<String, dynamic>?;
      if (pageable != null && pageable['totalPages'] is int) {
        _totalPages = pageable['totalPages'] as int;
      }

      final List<dynamic> content =
          data['content'] as List<dynamic>? ?? <dynamic>[];
      final List<DigimonItem> loadedDigimon = [];

      for (final rawItem in content) {
        if (rawItem is! Map<String, dynamic>) {
          continue;
        }

        final item = rawItem;
        final rawName = item['name'];
        final rawImage = item['image'];
        String? imageUrl = rawImage is String ? rawImage : null;
        final rawImages = item['images'];

        if ((imageUrl == null || imageUrl.isEmpty) && rawImages is List) {
          for (final rawImageData in rawImages) {
            if (rawImageData is Map<String, dynamic>) {
              final href = rawImageData['href'];
              if (href is String && href.isNotEmpty) {
                imageUrl = href;
                break;
              }
            }
          }
        }

        loadedDigimon.add(<String, dynamic>{
          'id': item['id'],
          'name': rawName is String ? rawName : 'Sin nombre',
          'image': imageUrl,
        });
      }

      return loadedDigimon;
    } catch (e) {
      debugPrint('Error: $e');
      rethrow;
    }
  }

  @override
  void dispose() {
    _pagingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lista de Digimon'),
        actions: [
          IconButton(
            onPressed: _pagingController.refresh,
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualizar',
          ),
        ],
      ),
      body: PagingListener<int, DigimonItem>(
        controller: _pagingController,
        builder: (context, state, fetchNextPage) {
          return RefreshIndicator(
            onRefresh: () async => _pagingController.refresh(),
            child: PagedListView<int, DigimonItem>(
              state: state,
              fetchNextPage: fetchNextPage,
              builderDelegate: PagedChildBuilderDelegate<DigimonItem>(
                itemBuilder: (context, digimon, index) {
                  final dynamic digimonId = digimon['id'] ?? (index + 1);
                  final String? imageUrl = digimon['image'] as String?;

                  return ListTile(
                    leading: (imageUrl != null && imageUrl.isNotEmpty)
                        ? Image.network(
                            imageUrl,
                            width: 60,
                            height: 60,
                            errorBuilder: (context, error, stackTrace) {
                              return const Icon(
                                Icons.image_not_supported,
                              );
                            },
                          )
                        : const Icon(Icons.image_not_supported),
                    title: Text(
                      (digimon['name']?.toString() ?? '').toUpperCase(),
                    ),
                    subtitle: Text('Digimon #$digimonId'),
                  );
                },
<<<<<<< Updated upstream
                firstPageProgressIndicatorBuilder: (context) => const Center(
                  child: DigimonLoadingIndicator(
                    message: 'Sincronizando con Digi-API...',
                  ),
                ),
                newPageProgressIndicatorBuilder: (context) => const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(
                    child: DigimonLoadingIndicator(
                      message: 'Sincronizando con Digi-API...',
                    ),
                  ),
                ),
=======
>>>>>>> Stashed changes
                firstPageErrorIndicatorBuilder: (context, error) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Error al cargar los Digimon: $error',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _pagingController.refresh,
                          child: const Text('Reintentar'),
                        ),
                      ],
                    ),
                  ),
                ),
                noItemsFoundIndicatorBuilder: (context) => const Center(
                  child: Text('No se encontraron Digimon.'),
                ),
                noMoreItemsIndicatorBuilder: (context) => const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(
                    child: Text('No hay más Digimon para mostrar.'),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}