import 'package:flutter/foundation.dart';
import '../models/article.dart';
import '../services/news_api_service.dart';

class NewsViewModel extends ChangeNotifier {
  final NewsApiService _apiService;

  NewsViewModel(this._apiService);

  /// Articles currently shown in the UI (after filters / search)
  List<Article> _articles = [];
  List<Article> get articles => _articles;

  /// Base list for the current category, WITHOUT any search filter.
  /// We use this to restore the full list when clearing search.
  List<Article> _baseArticles = [];

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  /// Selected category for filters ('' = all categories)
  String _selectedCategory = '';
  String get selectedCategory => _selectedCategory;

  /// Public method used by UI to load default headlines (no search query)
  Future<void> loadTopHeadlines() async {
    await _loadWithParams();
  }

  /// Internal helper that calls the API with current category and optional query.
  /// If [query] is null or empty, we treat it as "no search" and update _baseArticles.
  Future<void> _loadWithParams({String? query}) async {
    _setLoading(true);
    try {
      final fetched = await _apiService.fetchTopHeadlines(
        category: _selectedCategory.isEmpty ? null : _selectedCategory,
        query: (query != null && query.isNotEmpty) ? query : null,
      );

      if (query == null || query.isEmpty) {
        // This is a normal load (no search) -> update the base list.
        _baseArticles = fetched;
      }

      // Whatever we fetched is what we show now.
      _articles = fetched;
      _error = null;
    } catch (e) {
      _error = e.toString();
      debugPrint('loadTopHeadlines error: $_error');
      // NOTE: we keep existing _articles on error (if any)
    } finally {
      _setLoading(false);
    }
  }

  /// Change category (business / entertainment / general / health)
  /// and reload data from the API WITHOUT search.
  Future<void> setCategoryAndReload(String category) async {
    _selectedCategory = category;
    notifyListeners(); // so UI can highlight current category if needed
    await _loadWithParams(); // no query -> updates _baseArticles
  }

  /// Search with `q` parameter.
  /// - If online call succeeds: show fetched results, BUT do NOT change _baseArticles.
  /// - If online call fails but we have base data: do local search over _baseArticles.
  Future<void> search(String query) async {
    query = query.trim();

    // Empty query -> just restore full base list.
    if (query.isEmpty) {
      _restoreBase();
      return;
    }

    _setLoading(true);
    try {
      // Try online search first
      final fetched = await _apiService.fetchTopHeadlines(
        category: _selectedCategory.isEmpty ? null : _selectedCategory,
        query: query,
      );

      // IMPORTANT: do NOT overwrite _baseArticles here.
      // _baseArticles always keeps the unfiltered list for the current category.
      _articles = fetched;
      _error = null;
    } catch (e) {
      // If we have base data, treat as "no internet" and search locally.
      if (_baseArticles.isNotEmpty) {
        final locallyFiltered = _filterLocally(
          _baseArticles,
          query.toLowerCase(),
        );
        _articles = locallyFiltered;
        _error = null; // "No Results Found" is handled via articles.isEmpty
      } else {
        // No base data to search on
        _error = e.toString();
      }
    } finally {
      _setLoading(false);
    }
  }

  /// Clear search and restore the full unfiltered list for the current category.
  void clearSearch() {
    _error = null;
    _restoreBase();
  }

  void _restoreBase() {
    _articles = List<Article>.from(_baseArticles);
    notifyListeners();
  }

  /// Local filter used when no internet but we have base data.
  List<Article> _filterLocally(List<Article> source, String lowerQuery) {
    return source.where((a) {
      final title = a.title.toLowerCase();
      final desc = (a.description ?? '').toLowerCase();
      return title.contains(lowerQuery) || desc.contains(lowerQuery);
    }).toList();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
