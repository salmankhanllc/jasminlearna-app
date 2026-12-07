import 'package:flutter/material.dart';

import '../services/api.dart';
import '../theme.dart';
import '../widgets/anim.dart';
import 'home.dart';
import 'lesson_detail.dart';

/// All published lessons, with a category filter — the same lessons the
/// teacher publishes on the website.
class LessonsScreen extends StatefulWidget {
  const LessonsScreen({super.key});

  @override
  State<LessonsScreen> createState() => _LessonsScreenState();
}

class _LessonsScreenState extends State<LessonsScreen> {
  List<Article> _articles = [];
  List<Category> _categories = [];
  String? _filterCategoryId;
  bool _loading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final results = await Future.wait([api.fetchArticles(), api.fetchCategories()]);
      if (mounted) {
        setState(() {
          _articles = results[0] as List<Article>;
          _categories = results[1] as List<Category>;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _failed = true;
        });
      }
    }
  }

  String? _categoryName(String? id) {
    if (id == null) return null;
    for (final c in _categories) {
      if (c.id == id) return c.name;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final visible = _filterCategoryId == null
        ? _articles
        : _articles.where((a) => a.categoryId == _filterCategoryId).toList();
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
        children: [
          const Eyebrow('Free self-study lessons'),
          const SizedBox(height: 6),
          Text('Lessons', style: t.headlineMedium),
          const SizedBox(height: 6),
          Text(
            'Every lesson is written by teacher Jasmin. New lessons appear here as soon as they are published.',
            style: t.bodyMedium,
          ),
          const SizedBox(height: 14),
          if (_categories.isNotEmpty)
            SizedBox(
              height: 38,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: const Text('All'),
                      selected: _filterCategoryId == null,
                      onSelected: (_) => setState(() => _filterCategoryId = null),
                    ),
                  ),
                  ..._categories.map(
                    (c) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(c.name),
                        selected: _filterCategoryId == c.id,
                        onSelected: (_) => setState(() => _filterCategoryId = c.id),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 14),
          if (_loading)
            const Column(
              children: [
                ShimmerBox(height: 190),
                SizedBox(height: 12),
                ShimmerBox(height: 190),
                SizedBox(height: 12),
                ShimmerBox(height: 190),
              ],
            )
          else if (_failed)
            _message(
              'The lessons could not be loaded. Check your connection and pull down to try again.',
            )
          else if (visible.isEmpty)
            _message('No lessons here yet \u2014 please check again soon.')
          else
            ...visible.asMap().entries.map((e) => Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: FadeInSlide(
                    delay: Duration(milliseconds: 90 * e.key),
                    child: LessonCard(
                      article: e.value,
                      index: e.key,
                      categoryName: _categoryName(e.value.categoryId),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => LessonDetailScreen(article: e.value)),
                      ),
                    ),
                  ),
                )),
        ],
      ),
    );
  }

  Widget _message(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Center(
        child: Text(text, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium),
      ),
    );
  }
}
