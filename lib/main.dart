import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:pokemonapi/screens/digimon_detail_screen.dart';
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

class DigimonApp extends StatefulWidget {
  const DigimonApp({super.key});

  @override
  State<DigimonApp> createState() => _DigimonAppState();
}

class _DigimonAppState extends State<DigimonApp> {
  ThemeMode _themeMode = ThemeMode.system;

  void _toggleThemeMode() {
    setState(() {
      _themeMode =
          _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    const Color seedColor = Color(0xFFFF6B00);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Digimon API',
      themeMode: _themeMode,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: seedColor,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: seedColor,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: DigimonList(
        isDarkMode: _themeMode == ThemeMode.dark,
        onToggleTheme: _toggleThemeMode,
      ),
    );
  }
}

class DigimonList extends StatefulWidget {
  const DigimonList({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  @override
  State<DigimonList> createState() => _DigimonListState();
}

class _DigimonListState extends State<DigimonList> {
  static const int _pageSize = 30;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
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

  List<DigimonItem> _filterItems(List<DigimonItem> items) {
    final String query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) {
      return items;
    }

    return items.where((item) {
      final String name = (item['name']?.toString() ?? '').toLowerCase();
      final String id = (item['id']?.toString() ?? '').toLowerCase();
      return name.contains(query) || id.contains(query);
    }).toList();
  }

  int _calculateCrossAxisCount(double width) {
    if (width >= 1000) {
      return 4;
    }
    if (width >= 650) {
      return 3;
    }
    return 2;
  }

  @override
  void dispose() {
    _searchController.dispose();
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
            onPressed: widget.onToggleTheme,
            icon: Icon(
              widget.isDarkMode ? Icons.light_mode : Icons.dark_mode,
            ),
            tooltip: widget.isDarkMode ? 'Tema claro' : 'Tema oscuro',
          ),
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
          final List<DigimonItem> allItems = state.items ?? <DigimonItem>[];
          final List<DigimonItem> filteredItems = _filterItems(allItems);
          final bool isFiltering = _searchQuery.trim().isNotEmpty;

          final PagingState<int, DigimonItem> displayState = isFiltering
              ? PagingState<int, DigimonItem>(
                  pages: <List<DigimonItem>>[filteredItems],
                  keys: const <int>[0],
                  hasNextPage: false,
                  isLoading: false,
                  error: state.error,
                )
              : state;

          final int loadedCount = allItems.length;
          final String counterText = isFiltering
              ? 'Coincidencias: ${filteredItems.length} de $loadedCount'
              : (_totalElements != null
                  ? 'Mostrados: $loadedCount de $_totalElements'
                  : 'Mostrados: $loadedCount');

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                  decoration: InputDecoration(
                    hintText: 'Buscar por nombre o ID...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() {
                                _searchQuery = '';
                              });
                            },
                            icon: const Icon(Icons.clear),
                            tooltip: 'Limpiar búsqueda',
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    isDense: true,
                  ),
                ),
              ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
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
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final int crossAxisCount =
                        _calculateCrossAxisCount(constraints.maxWidth);

                    return RefreshIndicator(
                      onRefresh: () async => _pagingController.refresh(),
                      child: PagedGridView<int, DigimonItem>(
                        state: displayState,
                        fetchNextPage: isFiltering ? () {} : fetchNextPage,
                        padding: const EdgeInsets.all(12),
                        gridDelegate:
                            SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.82,
                        ),
                        builderDelegate:
                            PagedChildBuilderDelegate<DigimonItem>(
                          itemBuilder: (context, digimon, index) {
                            final dynamic digimonId =
                                digimon['id'] ?? (index + 1);
                            final String? imageUrl =
                                digimon['image'] as String?;
                            final String formattedName = _capitalizeFirstLetter(
                              digimon['name']?.toString() ?? '',
                            );

                            return Card(
                              clipBehavior: Clip.antiAlias,
                              elevation: 2,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: InkWell(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute<void>(
                                      builder: (context) => DigimonDetailScreen(
                                        digimonId: digimonId,
                                        initialName: formattedName,
                                        initialImage: imageUrl,
                                      ),
                                    ),
                                  );
                                },
                                child: Padding(
                                  padding: const EdgeInsets.all(10),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Expanded(
                                        child: (imageUrl != null &&
                                                imageUrl.isNotEmpty)
                                            ? Image.network(
                                                imageUrl,
                                                fit: BoxFit.contain,
                                                errorBuilder:
                                                    (context, error, stackTrace) {
                                                  return const Icon(
                                                    Icons.image_not_supported,
                                                    size: 48,
                                                  );
                                                },
                                              )
                                            : const Icon(
                                                Icons.image_not_supported,
                                                size: 48,
                                              ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        formattedName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        textAlign: TextAlign.center,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleSmall
                                            ?.copyWith(
                                              fontWeight: FontWeight.bold,
                                            ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Digimon #$digimonId',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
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
                          firstPageErrorIndicatorBuilder: (context, error) =>
                              Center(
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
                          noItemsFoundIndicatorBuilder: (context) => Center(
                            child: Text(
                              isFiltering
                                  ? 'No hay coincidencias para "$_searchQuery".'
                                  : 'No se encontraron Digimon.',
                              textAlign: TextAlign.center,
                            ),
                          ),
                          noMoreItemsIndicatorBuilder: (context) =>
                              const Padding(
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
              ),
            ],
          );
        },
      ),
    );
  }
}