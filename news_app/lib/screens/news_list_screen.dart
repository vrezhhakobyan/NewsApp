import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/news_view_model.dart';
import '../models/article.dart';
import 'news_details_screen.dart';

class NewsListScreen extends StatefulWidget {
  const NewsListScreen({super.key});

  @override
  State<NewsListScreen> createState() => _NewsListScreenState();
}

class _NewsListScreenState extends State<NewsListScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<NewsViewModel>().loadTopHeadlines());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('News')),
      body: Consumer<NewsViewModel>(
        builder: (context, vm, _) {
          // First load
          if (vm.isLoading && vm.articles.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          // Error and no data at all
          if (vm.error != null && vm.articles.isEmpty) {
            return Center(child: Text('Error: ${vm.error}'));
          }

          // Normal case: just show the list (NO RefreshIndicator for now)
          if (vm.articles.isEmpty) {
            return const Center(child: Text('No news found'));
          }

          return ListView.builder(
            itemCount: vm.articles.length,
            itemBuilder: (context, index) {
              final article = vm.articles[index];
              return _ArticleTile(article: article);
            },
          );
        },
      ),
    );
  }
}

class _ArticleTile extends StatelessWidget {
  final Article article;

  const _ArticleTile({required this.article});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: article.imageUrl != null
          ? ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: Image.network(
                article.imageUrl!,
                width: 60,
                height: 60,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return const SizedBox(
                    width: 60,
                    height: 60,
                    child: Icon(Icons.broken_image),
                  );
                },
              ),
            )
          : const SizedBox(
              width: 60,
              height: 60,
              child: Icon(Icons.image_not_supported),
            ),
      title: Text(article.title, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: Text(article.sourceName ?? ''),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => NewsDetailsScreen(article: article),
          ),
        );
      },
    );
  }
}
