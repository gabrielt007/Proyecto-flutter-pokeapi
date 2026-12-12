import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:pokemonapi/widgets/digimon_loading_indicator.dart';

typedef DigimonItem = Map<String, dynamic>;

void main() {
  runApp(const DigimonApp());
}

String _capitalizeFirstLetter(String text) {
  final String trimmed = text.trim();
  if (trimmed.isEmpty) {
    return '';
  }
  return '${trimmed[0].toUpperCase()}${trimmed.substring(1).toLowerCase()}';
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
  static const int _pageSize = 30;
  int? _totalPages;
  int? _totalElements;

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
      if (pageable != null) {
        if (pageable['totalPages'] is int) {
          _totalPages = pageable['totalPages'] as int;
        }
        if (pageable['totalElements'] is int) {
          _totalElements = pageable['totalElements'] as int;
        }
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
          final int loadedCount = state.items?.length ?? 0;
          final String counterText = _totalElements != null
              ? 'Mostrados: $loadedCount de $_totalElements'
              : 'Mostrados: $loadedCount';

          return Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      counterText,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    Text(
                      'Por página: $_pageSize',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async => _pagingController.refresh(),
                  child: PagedListView<int, DigimonItem>(
                    state: state,
                    fetchNextPage: fetchNextPage,
                    builderDelegate: PagedChildBuilderDelegate<DigimonItem>(
                      itemBuilder: (context, digimon, index) {
                        final dynamic digimonId = digimon['id'] ?? (index + 1);
                        final String? imageUrl = digimon['image'] as String?;
                        final String formattedName = _capitalizeFirstLetter(
                          digimon['name']?.toString() ?? '',
                        );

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
                          title: Text(formattedName),
                          subtitle: Text('Digimon #$digimonId'),
                        );
                      },
                      firstPageProgressIndicatorBuilder: (context) =>
                          const Center(
                        child: DigimonLoadingIndicator(
                          message: 'Sincronizando con Digi-API...',
                        ),
                      ),
                      newPageProgressIndicatorBuilder: (context) =>
                          const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Center(
                          child: DigimonLoadingIndicator(
                            message: 'Sincronizando con Digi-API...',
                          ),
                        ),
                      ),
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
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}