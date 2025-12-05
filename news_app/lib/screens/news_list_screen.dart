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
    // Load news ONCE when the screen is created
    Future.microtask(() => context.read<NewsViewModel>().loadTopHeadlines());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('News'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () async {
              final vm = context.read<NewsViewModel>();
              final selected = await _showCategoryBottomSheet(
                context,
                vm.selectedCategory,
              );
              if (selected != null) {
                await vm.setCategoryAndReload(selected);
              }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          const _SearchBar(),
          Expanded(
            child: Consumer<NewsViewModel>(
              builder: (context, vm, _) {
                // 1) First load with no data yet
                if (vm.isLoading && vm.articles.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }

                // 2) Error and no data at all (e.g., first load fails)
                if (vm.error != null && vm.articles.isEmpty) {
                  return Center(child: Text('Error: ${vm.error}'));
                }

                // 3) No results (e.g., search found nothing)
                if (vm.articles.isEmpty) {
                  return const Center(child: Text('No Results Found'));
                }

                // 4) Normal case: show list with pull-to-refresh
                return RefreshIndicator(
                  // IMPORTANT: pass a function, not vm.loadTopHeadlines()
                  onRefresh: () => vm.loadTopHeadlines(),
                  child: ListView.builder(
                    itemCount: vm.articles.length,
                    itemBuilder: (context, index) {
                      final article = vm.articles[index];
                      return _ArticleTile(article: article);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Search bar with text field, Search button and clear button
class _SearchBar extends StatefulWidget {
  const _SearchBar();

  @override
  State<_SearchBar> createState() => _SearchBarState();
}

class _SearchBarState extends State<_SearchBar> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onSearch() async {
    final vm = context.read<NewsViewModel>();
    final query = _controller.text.trim();
    await vm.search(query);
  }

  void _onClear() {
    final vm = context.read<NewsViewModel>();
    _controller.clear();
    vm.clearSearch();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _controller.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: _onClear,
                      )
                    : null,
                hintText: 'Search',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (value) {
                // Show/hide clear button
                setState(() {});

                // If user deleted everything, restore full list automatically
                if (value.trim().isEmpty) {
                  final vm = context.read<NewsViewModel>();
                  vm.clearSearch();
                }
              },
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: _onSearch, // search only when button is tapped
            child: const Text('Search'),
          ),
        ],
      ),
    );
  }
}

/// Bottom sheet that lets the user pick a category
Future<String?> _showCategoryBottomSheet(BuildContext context, String current) {
  // Categories required by the homework: Business, Entertainment, General, Health
  final categories = ['business', 'entertainment', 'general', 'health'];

  return showModalBottomSheet<String>(
    context: context,
    builder: (context) {
      // Simple implementation: tap a category to apply immediately
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Select category',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ...categories.map((c) {
              final isSelected = c == current;
              final label = c[0].toUpperCase() + c.substring(1);
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context, c),
                  child: Text(
                    label,
                    style: TextStyle(
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                ),
              );
            }),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
          ],
        ),
      );
    },
  );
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
                // Avoid giant red error containers on Flutter Web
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
