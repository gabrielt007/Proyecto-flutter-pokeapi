import 'package:flutter/foundation.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:pokemonapi/models/digimon.dart';
import 'package:pokemonapi/services/digimon_service.dart';

class DigimonProvider extends ChangeNotifier {
  DigimonProvider({
    DigimonService? service,
    this.pageSize = 30,
  }) : _service = service ?? DigimonService();

  final DigimonService _service;
  final int pageSize;

  String _searchQuery = '';
  int? _totalPages;
  int? _totalElements;

  late final PagingController<int, Digimon> pagingController =
      PagingController<int, Digimon>(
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
    fetchPage: _fetchPage,
  );

  String get searchQuery => _searchQuery;
  bool get isFiltering => _searchQuery.trim().isNotEmpty;
  int? get totalElements => _totalElements;

  Future<List<Digimon>> _fetchPage(int pageKey) async {
    try {
      final DigimonPageResult result = await _service.fetchDigimonPage(
        page: pageKey,
        pageSize: pageSize,
      );

      _totalPages = result.totalPages ?? _totalPages;
      _totalElements = result.totalElements ?? _totalElements;
      notifyListeners();

      return result.items;
    } catch (e) {
      debugPrint('Error: $e');
      rethrow;
    }
  }

  void updateSearchQuery(String query) {
    if (_searchQuery == query) {
      return;
    }
    _searchQuery = query;
    notifyListeners();
  }

  void clearSearch() {
    if (_searchQuery.isEmpty) {
      return;
    }
    _searchQuery = '';
    notifyListeners();
  }

  List<Digimon> filterItems(List<Digimon> items) {
    final String normalized = _searchQuery.trim().toLowerCase();
    if (normalized.isEmpty) {
      return items;
    }

    return items.where((item) {
      final bool matchesName = item.name.toLowerCase().contains(normalized);
      final bool matchesId = item.id.toString().contains(normalized);
      return matchesName || matchesId;
    }).toList();
  }

  void refresh() {
    pagingController.refresh();
  }

  @override
  void dispose() {
    pagingController.dispose();
    super.dispose();
  }
}