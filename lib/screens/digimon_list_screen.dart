import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokemonapi/models/digimon.dart';
import 'package:pokemonapi/providers/digimon_provider.dart';
import 'package:pokemonapi/screens/digimon_detail_screen.dart';
import 'package:pokemonapi/widgets/digimon_loading_indicator.dart';

class DigimonListScreen extends StatefulWidget {
  const DigimonListScreen({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  @override
  State<DigimonListScreen> createState() => _DigimonListScreenState();
}

class _DigimonListScreenState extends State<DigimonListScreen> {
  final DigimonProvider _provider = DigimonProvider();
  final TextEditingController _searchController = TextEditingController();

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
    _provider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _provider,
      builder: (context, _) {
        final bool isFiltering = _provider.isFiltering;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Lista de Digimon'),
            actions: [
              IconButton(
                onPressed: _provider.toggleOnlyFavorites,
                icon: Icon(
                  _provider.onlyFavorites
                      ? Icons.favorite
                      : Icons.favorite_border,
                ),
                tooltip: _provider.onlyFavorites
                    ? 'Mostrar todos'
                    : 'Solo favoritos (${_provider.favoritesCount})',
              ),
              IconButton(
                onPressed: widget.onToggleTheme,
                icon: Icon(
                  widget.isDarkMode ? Icons.light_mode : Icons.dark_mode,
                ),
                tooltip: widget.isDarkMode ? 'Tema claro' : 'Tema oscuro',
              ),
              IconButton(
                onPressed: _provider.refresh,
                icon: const Icon(Icons.refresh),
                tooltip: 'Actualizar',
              ),
            ],
          ),
          body: PagingListener<int, Digimon>(
            controller: _provider.pagingController,
            builder: (context, state, fetchNextPage) {
              final List<Digimon> allItems = state.items ?? const <Digimon>[];
              final List<Digimon> filteredItems =
                  _provider.filterItems(allItems);

              final PagingState<int, Digimon> displayState = isFiltering
                  ? PagingState<int, Digimon>(
                      pages: <List<Digimon>>[filteredItems],
                      keys: const <int>[0],
                      hasNextPage: false,
                      isLoading: false,
                      error: state.error,
                    )
                  : state;

              final int loadedCount = allItems.length;
              final int? totalElements = _provider.totalElements;
              final String counterText = isFiltering
                  ? 'Coincidencias: ${filteredItems.length} de $loadedCount'
                  : (totalElements != null
                      ? 'Mostrados: $loadedCount de $totalElements'
                      : 'Mostrados: $loadedCount');

              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                    child: TextField(
                      controller: _searchController,
                      onChanged: _provider.updateSearchQuery,
                      decoration: InputDecoration(
                        hintText: 'Buscar por nombre o ID...',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _provider.searchQuery.isNotEmpty
                            ? IconButton(
                                onPressed: () {
                                  _searchController.clear();
                                  _provider.clearSearch();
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
                    color:
                        Theme.of(context).colorScheme.surfaceContainerHighest,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          counterText,
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                        ),
                        Text(
                          'Favoritos: ${_provider.favoritesCount}',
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
                          onRefresh: () async => _provider.refresh(),
                          child: PagedGridView<int, Digimon>(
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
                                PagedChildBuilderDelegate<Digimon>(
                              itemBuilder: (context, digimon, index) {
                                final String? imageUrl = digimon.imageUrl;
                                final bool isFav =
                                    _provider.isFavorite(digimon.id);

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
                                          builder: (context) =>
                                              DigimonDetailScreen(
                                            digimonId: digimon.id,
                                            initialName: digimon.formattedName,
                                            initialImage: imageUrl,
                                          ),
                                        ),
                                      );
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.all(10),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Align(
                                            alignment: Alignment.topRight,
                                            child: IconButton(
                                              visualDensity:
                                                  VisualDensity.compact,
                                              padding: EdgeInsets.zero,
                                              constraints:
                                                  const BoxConstraints(),
                                              onPressed: () => _provider
                                                  .toggleFavorite(digimon.id),
                                              icon: Icon(
                                                isFav
                                                    ? Icons.favorite
                                                    : Icons.favorite_border,
                                                color: isFav
                                                    ? Theme.of(context)
                                                        .colorScheme
                                                        .primary
                                                    : null,
                                              ),
                                              tooltip: isFav
                                                  ? 'Quitar de favoritos'
                                                  : 'Agregar a favoritos',
                                            ),
                                          ),
                                          Expanded(
                                            child: (imageUrl != null &&
                                                    imageUrl.isNotEmpty)
                                                ? Image.network(
                                                    imageUrl,
                                                    fit: BoxFit.contain,
                                                    errorBuilder: (context,
                                                        error, stackTrace) {
                                                      return const Icon(
                                                        Icons
                                                            .image_not_supported,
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
                                            digimon.formattedName,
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
                                            'Digimon #${digimon.id}',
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
                              firstPageErrorIndicatorBuilder:
                                  (context, error) => Center(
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
                                        onPressed: _provider.refresh,
                                        child: const Text('Reintentar'),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              noItemsFoundIndicatorBuilder: (context) => Center(
                                child: Text(
                                  isFiltering
                                      ? 'No hay coincidencias con el filtro actual.'
                                      : 'No se encontraron Digimon.',
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              noMoreItemsIndicatorBuilder: (context) =>
                                  const Padding(
                                padding: EdgeInsets.symmetric(vertical: 16),
                                child: Center(
                                  child: Text(
                                      'No hay más Digimon para mostrar.'),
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
      },
    );
  }
}