import 'dart:async';

import 'package:provider/provider.dart';
import 'package:testapp/article/article_list.dart';
import 'package:testapp/model/article_model.dart';
import 'package:testapp/services/news_service.dart';
import 'package:testapp/provider/reader_provider.dart';
import 'package:testapp/provider/news_provider.dart';
import 'package:material_ui/material_ui.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final _categories = ['All', 'My topics', ...NewsService.sectionMap.keys];
  Timer? _timer;
  String _query = '';
  bool _oldest = false;

  void _submit(String value) {
    _timer?.cancel();
    setState(() => _query = value.trim());
  }

  void _clearSearch() {
    _searchController.clear();
    _submit('');
  }

  @override
  void dispose() {
    _timer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final topics = context.select<ReaderProvider, String>(
      (r) => r.topics.map((t) => NewsService.sectionMap[t]!).join('|'),
    );
    final colorScheme = Theme.of(context).colorScheme;

    return DefaultTabController(
      length: _categories.length,
      child: Scaffold(
        appBar: AppBar(title: const Text('Discover')),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'News from all over the world',
                style: TextStyle(
                  color: colorScheme.onSurfaceVariant,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SearchBar(
                controller: _searchController,
                hintText: 'Search for News...',
                elevation: const WidgetStatePropertyAll(0),
                backgroundColor: WidgetStatePropertyAll(
                  colorScheme.surfaceContainerLow,
                ),
                shape: WidgetStatePropertyAll(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                hintStyle: WidgetStatePropertyAll<TextStyle>(
                  TextStyle(
                    color: colorScheme.onSurfaceVariant,
                    fontSize: 16,
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                leading: Icon(
                  Icons.search,
                  color: colorScheme.onSurfaceVariant,
                ),
                trailing: [
                  if (_searchController.text.isNotEmpty)
                    IconButton(
                      tooltip: 'Clear search',
                      icon: const Icon(Icons.clear),
                      onPressed: _clearSearch,
                    ),
                  PopupMenuButton<bool>(
                    tooltip: 'Sort articles',
                    initialValue: _oldest,
                    icon: Icon(
                      Icons.tune,
                      color: _oldest
                          ? colorScheme.primary
                          : colorScheme.onSurfaceVariant,
                    ),
                    onSelected: (value) => setState(() => _oldest = value),
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: false, child: Text('Newest first')),
                      PopupMenuItem(value: true, child: Text('Oldest first')),
                    ],
                  ),
                ],
                textInputAction: TextInputAction.search,
                onSubmitted: _submit,
                onChanged: (value) {
                  _timer?.cancel();
                  if (value.trim().isEmpty) {
                    _submit('');
                    return;
                  }
                  setState(() {});
                  _timer = Timer(
                    const Duration(milliseconds: 400),
                    () => _submit(value),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            TabBar(
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              indicatorColor: colorScheme.onSurface,
              indicatorSize: TabBarIndicatorSize.label,
              indicatorAnimation: TabIndicatorAnimation.elastic,
              labelColor: colorScheme.onSurface,
              unselectedLabelColor: colorScheme.onSurfaceVariant,
              labelStyle: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
              unselectedLabelStyle: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
              dividerColor: colorScheme.outlineVariant,
              tabs: _categories.map((cat) => Tab(text: cat)).toList(),
            ),
            Expanded(
              child: TabBarView(
                children: _categories.map((category) {
                  if (category == 'My topics' && topics.isEmpty) {
                    return const Center(
                      child: Text('Choose your preferred topics in Profile.'),
                    );
                  }
                  final section = category == 'My topics'
                      ? topics
                      : NewsService.sectionMap[category];
                  if (section == null && _query.isEmpty && !_oldest) {
                    return Consumer<NewsProvider>(
                      builder: (context, news, _) {
                        if (news.isLoading) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }
                        if (news.error != null) {
                          return _Retry(onRetry: news.loadTopNews);
                        }
                        return ArticleList(
                          articles: news.articles,
                          emptyMessage: 'No news available',
                        );
                      },
                    );
                  }
                  return _Results(
                    key: ValueKey((section, _query, _oldest)),
                    section: section,
                    query: _query,
                    oldest: _oldest,
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Results extends StatefulWidget {
  const _Results({
    super.key,
    required this.section,
    required this.query,
    required this.oldest,
  });
  final String? section;
  final String query;
  final bool oldest;
  @override
  State<_Results> createState() => _ResultsState();
}

class _ResultsState extends State<_Results> {
  late Future<List<Article>> _results;
  Future<List<Article>> _fetch() => context.read<NewsService>().fetchArticles(
    sectionId: widget.section,
    query: widget.query,
    oldestFirst: widget.oldest,
  );
  @override
  void initState() {
    super.initState();
    _results = _fetch();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<List<Article>>(
    future: _results,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Center(child: CircularProgressIndicator());
      }
      if (snapshot.hasError) {
        return _Retry(onRetry: () => setState(() => _results = _fetch()));
      }
      return ArticleList(
        articles: snapshot.requireData,
        emptyMessage: 'No matching articles. Try another topic or search term.',
      );
    },
  );
}

class _Retry extends StatelessWidget {
  const _Retry({required this.onRetry});
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('Could not load articles.'),
        TextButton(onPressed: onRetry, child: const Text('Retry')),
      ],
    ),
  );
}
