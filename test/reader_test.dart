import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:testapp/model/article_model.dart';
import 'package:testapp/profile/profile_screen.dart';
import 'package:testapp/provider/news_provider.dart';
import 'package:testapp/provider/reader_provider.dart';
import 'package:testapp/provider/theme_provider.dart';
import 'package:testapp/search/search_screen.dart';
import 'package:testapp/services/news_service.dart';

Article story(String title) => Article.fromJson({
  'id': title,
  'webTitle': title,
  'sectionId': 'science',
  'fields': {'bodyText': 'Story body'},
});

class FakeNews extends NewsService {
  String? lastSection;
  String? lastQuery;
  @override
  Future<List<Article>> fetchArticles({
    String? category,
    String? sectionId,
    String? query,
    int pageSize = 15,
    bool oldestFirst = false,
  }) async {
    lastSection = sectionId;
    lastQuery = query;
    return [story('Moon news')];
  }
}

void main() {
  late SharedPreferences prefs;
  late ReaderProvider reader;
  late FakeNews service;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    reader = ReaderProvider(prefs);
    service = FakeNews();
  });

  Widget app(Widget screen) => MultiProvider(
    providers: [
      Provider<NewsService>.value(value: service),
      ChangeNotifierProvider.value(value: reader),
      ChangeNotifierProvider(create: (_) => NewsProvider(service)),
      ChangeNotifierProvider(create: (_) => ThemeProvider(prefs)),
    ],
    child: MaterialApp(home: screen),
  );

  test('local library and preferences survive reload', () async {
    reader.updateProfile('Alex', '');
    reader.setTopic('Science', true);
    reader.setSize('Large');
    reader.toggleSaved(story('Saved'));
    for (var i = 0; i < 55; i++) {
      reader.recordRead(story('Story $i'));
    }
    reader.recordRead(story('Story 10'));
    reader.setHistory(false);
    reader.recordRead(story('Ignored'));
    await prefs.reload();
    final restored = ReaderProvider(prefs);
    expect(restored.name, 'Alex');
    expect(restored.bodySize, 19);
    expect(restored.topics, {'Science'});
    expect(restored.history.length, 50);
    expect(restored.history.first.id, 'Story 10');
    expect(restored.history.where((a) => a.id == 'Story 10').length, 1);
    restored.clearHistory();
    expect(restored.history, isEmpty);
    expect(restored.saved.single.bodyText, 'Story body');
    restored.toggleSaved(story('Saved'));
    expect(restored.saved, isEmpty);
  });

  testWidgets('search by keyword and preferred sections, read and bookmark', (
    tester,
  ) async {
    reader.setTopic('Science', true);
    reader.setTopic('Business', true);
    await tester.pumpWidget(app(const SearchScreen()));
    await tester.enterText(find.byType(EditableText), ' moon ');
    await tester.pump(const Duration(milliseconds: 450));
    await tester.pumpAndSettle();
    expect(service.lastQuery, 'moon');
    expect(find.text('Moon news'), findsOneWidget);
    await tester.tap(find.text('My topics'));
    await tester.pumpAndSettle();
    expect(service.lastSection, 'science|business');
    await tester.tap(find.text('Moon news'));
    await tester.pumpAndSettle();
    expect(find.text('Story body'), findsOneWidget);
    expect(reader.history.single.id, 'Moon news');
    await tester.tap(find.byTooltip('Save article'));
    await tester.pumpAndSettle();
    expect(reader.saved.single.id, 'Moon news');
  });

  testWidgets('edit profile and remove a saved story from library', (
    tester,
  ) async {
    reader.toggleSaved(story('Bookmarked'));
    await tester.pumpWidget(app(const ProfileScreen()));
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Alex');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Alex'), findsOneWidget);
    await tester.tap(find.text('Saved Articles'));
    await tester.pumpAndSettle();
    expect(find.text('Bookmarked'), findsOneWidget);
    await tester.tap(find.byTooltip('Remove bookmark'));
    await tester.pumpAndSettle();
    expect(reader.saved, isEmpty);
  });
}
