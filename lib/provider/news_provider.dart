import 'package:material_ui/material_ui.dart';
import 'package:testapp/model/article_model.dart';
import 'package:testapp/services/news_service.dart';

class NewsProvider extends ChangeNotifier {
  NewsProvider(this._service);
  final NewsService _service;

  List<Article> _article = [];
  bool _isLoading = false;
  String? _error;

  final Map<String, int> _sectionReadCounts = {};
  final Map<String, String> _sectionNames = {};
  String? _topSectionId;
  List<Article> _recommendedArticles = [];
  bool _isLoadingRecommendations = false;

  List<Article> get articles => _article;
  bool get isLoading => _isLoading;

  String? get error => _error;

  List<Article> get recommendedArticles => _recommendedArticles;
  bool get isLoadingRecommendations => _isLoadingRecommendations;

  String? get topSectionName =>
      _topSectionId != null ? _sectionNames[_topSectionId] : null;

  Future<void> loadTopNews() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _article = await _service.fetchArticles();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Tracks which section the user reads most and refreshes recommendations
  /// whenever their top section changes.
  void recordArticleRead(Article article) {
    if (article.sectionId.isEmpty) return;

    _sectionReadCounts[article.sectionId] =
        (_sectionReadCounts[article.sectionId] ?? 0) + 1;
    _sectionNames[article.sectionId] = article.section;

    String bestSectionId = _sectionReadCounts.keys.first;
    int bestCount = _sectionReadCounts[bestSectionId]!;
    for (final entry in _sectionReadCounts.entries) {
      if (entry.value > bestCount) {
        bestSectionId = entry.key;
        bestCount = entry.value;
      }
    }

    if (bestSectionId != _topSectionId || _recommendedArticles.isEmpty) {
      _topSectionId = bestSectionId;
      loadRecommendations(excludeArticleId: article.id);
    }
  }

  Future<void> loadRecommendations({String? excludeArticleId}) async {
    final sectionId = _topSectionId;
    if (sectionId == null || sectionId.isEmpty) return;

    _isLoadingRecommendations = true;
    notifyListeners();
    try {
      final fetched = await _service.fetchArticles(
        sectionId: sectionId,
        pageSize: 8,
      );
      _recommendedArticles = fetched
          .where((a) => a.id != excludeArticleId)
          .take(5)
          .toList();
    } catch (_) {
      // Keep any previously loaded recommendations on transient failure.
    } finally {
      _isLoadingRecommendations = false;
      notifyListeners();
    }
  }
}
