import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:testapp/article/article_screen.dart';
import 'package:testapp/model/article_model.dart';
import 'package:testapp/provider/reader_provider.dart';

class ArticleList extends StatelessWidget {
  const ArticleList({
    super.key,
    required this.articles,
    required this.emptyMessage,
  });
  final List<Article> articles;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    if (articles.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(emptyMessage, textAlign: TextAlign.center),
        ),
      );
    }
    final reader = context.watch<ReaderProvider>();
    return ListView.separated(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      itemCount: articles.length,
      separatorBuilder: (_, _) =>
          const Divider(height: 1, indent: 16, endIndent: 16),
      itemBuilder: (context, index) {
        final article = articles[index];
        final saved = reader.isSaved(article);
        final date = DateTime.tryParse(article.publishedAt)?.toLocal();
        return ListTile(
          contentPadding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
          title: Text(
            article.title,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            [
              article.section,
              if (date != null)
                MaterialLocalizations.of(context).formatMediumDate(date),
            ].join(' · '),
          ),
          trailing: IconButton(
            tooltip: saved ? 'Remove bookmark' : 'Save article',
            icon: Icon(saved ? Icons.bookmark : Icons.bookmark_border),
            onPressed: () => reader.toggleSaved(article),
          ),
          onTap: () => openArticle(context, article),
        );
      },
    );
  }
}
