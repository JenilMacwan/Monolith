import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:testapp/model/article_model.dart';
import 'package:testapp/services/news_service.dart';

class ReaderProvider extends ChangeNotifier {
  final SharedPreferences _prefs;
  ReaderProvider(this._prefs);

  String get name => _prefs.getString('name') ?? '';
  String get email => _prefs.getString('email') ?? '';
  String get textSize => _prefs.getString('textSize') ?? 'Medium';
  double get bodySize => switch (textSize) {
    'Large' => 19,
    'Small' => 13,
    _ => 15,
  };
  bool get keepHistory => _prefs.getBool('keepHistory') ?? true;
  Set<String> get topics => (_prefs.getStringList('topics') ?? [])
      .where(NewsService.sectionMap.containsKey)
      .toSet();

  List<Article> _restore(String key) => [
    for (final entry in _prefs.getStringList(key) ?? <String>[])
      Article.fromJson(jsonDecode(entry) as Map<String, dynamic>),
  ];
  late final _saved = _restore('saved');
  late final _history = _restore('history');
  List<Article> get saved => List.unmodifiable(_saved);
  List<Article> get history => List.unmodifiable(_history);
  bool isSaved(Article article) => _saved.any((a) => a.id == article.id);

  void updateProfile(String name, String email) {
    _prefs.setString('name', name.trim());
    _prefs.setString('email', email.trim());
    notifyListeners();
  }

  void setTopic(String topic, bool selected) {
    final next = topics;
    if (selected) {
      next.add(topic);
    } else {
      next.remove(topic);
    }
    _prefs.setStringList('topics', next.toList());
    notifyListeners();
  }

  void setSize(String size) {
    _prefs.setString('textSize', size);
    notifyListeners();
  }

  void setHistory(bool enabled) {
    _prefs.setBool('keepHistory', enabled);
    notifyListeners();
  }

  void _store(String key, List<Article> articles) {
    _prefs.setStringList(
      key,
      articles.map((a) => jsonEncode(a.toJson())).toList(),
    );
    notifyListeners();
  }

  void recordRead(Article article) {
    if (!keepHistory) return;
    _history.removeWhere((a) => a.id == article.id);
    _history.insert(0, article);
    if (_history.length > 50) _history.removeLast();
    _store('history', _history);
  }

  void clearHistory() {
    _history.clear();
    _store('history', _history);
  }

  void toggleSaved(Article article) {
    if (isSaved(article)) {
      _saved.removeWhere((a) => a.id == article.id);
    } else {
      _saved.insert(0, article);
    }
    _store('saved', _saved);
  }
}
