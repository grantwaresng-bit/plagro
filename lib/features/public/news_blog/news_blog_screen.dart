import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/plagro_page_shell.dart';

class NewsBlogScreen extends StatefulWidget {
  const NewsBlogScreen({super.key});

  @override
  State<NewsBlogScreen> createState() => _NewsBlogScreenState();
}

class _NewsBlogScreenState extends State<NewsBlogScreen> {
  final _supabase = Supabase.instance.client;
  List<Map<String, dynamic>> _posts = [];
  String _filter = 'all'; // 'all' | 'news' | 'blog'
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadPosts();
  }

  Future<void> _loadPosts() async {
    final rows = await _supabase
        .from('posts')
        .select()
        .eq('is_published', true)
        .order('published_at', ascending: false);
    if (mounted) {
      setState(() {
        _posts = List<Map<String, dynamic>>.from(rows);
        _loading = false;
      });
    }
  }

  List<Map<String, dynamic>> get _visiblePosts {
    if (_filter == 'all') return _posts;
    return _posts.where((p) => p['post_type'] == _filter).toList();
  }

  void _openArticleModal(Map<String, dynamic> post) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(post['title'] ?? ''),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'By ${post['author_name'] ?? 'PLAGRO Editorial'}',
                style: const TextStyle(
                  color: PlagroColors.burnishedGold,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                post['content'] ?? '',
                style: const TextStyle(height: 1.65),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PlagroPageShell(
      sectionEyebrow: 'Insights & Announcements',
      pageTitle: 'News & Blog',
      pageSubtitle:
      'Articles, teachings, and updates from Platform for Greatness Outreach.',
      body: _loading
          ? const Padding(
        padding: EdgeInsets.all(64),
        child: Center(child: CircularProgressIndicator()),
      )
          : Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 56),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1040),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 10,
                  children: [
                    ChoiceChip(
                      label: const Text('All'),
                      selected: _filter == 'all',
                      selectedColor: PlagroColors.royalGold,
                      onSelected: (_) => setState(() => _filter = 'all'),
                    ),
                    ChoiceChip(
                      label: const Text('Blog Articles'),
                      selected: _filter == 'blog',
                      selectedColor: PlagroColors.royalGold,
                      onSelected: (_) => setState(() => _filter = 'blog'),
                    ),
                    ChoiceChip(
                      label: const Text('News'),
                      selected: _filter == 'news',
                      selectedColor: PlagroColors.royalGold,
                      onSelected: (_) => setState(() => _filter = 'news'),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                ..._visiblePosts.map(
                      (post) => Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: Card(
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(24),
                        title: Text(
                          post['title'] ?? '',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(post['summary'] ?? ''),
                        ),
                        trailing: ElevatedButton(
                          onPressed: () => _openArticleModal(post),
                          child: const Text('READ'),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}