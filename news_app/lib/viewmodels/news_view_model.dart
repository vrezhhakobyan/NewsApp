import 'package:flutter/foundation.dart';
import '../models/article.dart';
import '../services/news_api_service.dart';

class NewsViewModel extends ChangeNotifier {
  final NewsApiService _apiService;

  NewsViewModel(this._apiService);

  List<Article> _articles = [];
  List<Article> get articles => _articles;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  String _selectedCategory = '';
  String get selectedCategory => _selectedCategory;

  Future<void> loadTopHeadlines() async {
    _setLoading(true);
    try {
      final fetched = await _apiService.fetchTopHeadlines();
      _articles = fetched;
      _error = null; 
    } catch (e) {

      _error = e.toString();
      debugPrint('loadTopHeadlines error: $_error');
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
