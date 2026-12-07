import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config.dart';
import '../services/api.dart';
import '../theme.dart';
import 'lesson_detail.dart';

/// Academy home: welcome, the two study paths, latest lessons and contact.
class HomeScreen extends StatefulWidget {
  final void Function(int tab) goToTab;
  const HomeScreen({super.key, required this.goToTab});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Article> _latest = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final all = await api.fetchArticles();
      if (mounted) {
        setState(() {
          _latest = all.take(3).toList();
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _open(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        // ---- hero ----
        Container(
          width: double.infinity,
          color: JLColors.navy,
          padding: const EdgeInsets.fromLTRB(20, 26, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Eyebrow('Online English Academy'),
              const SizedBox(height: 10),
              const Text(
                'Learn English\nwith Confidence',
                style: TextStyle(
                  fontFamily: 'serif',
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  height: 1.12,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Free lessons, live online classes and a learners\u2019 chat \u2014 taught by Jasmin, for learners everywhere.',
                style: TextStyle(color: Color(0xFFD7E1EE), height: 1.45),
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  GoldButton('Start learning', onPressed: () => widget.goToTab(1)),
                  OutlinedButton(
                    onPressed: () => widget.goToTab(2),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white70),
                    ),
                    child: const Text('See the classes'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        // ---- two paths ----
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Eyebrow('Two ways to learn'),
              const SizedBox(height: 6),
              Text('Choose your path', style: t.titleLarge),
              const SizedBox(height: 12),
              _PathCard(
                icon: Icons.menu_book,
                title: 'Learn on your own \u2014 free',
                text: 'Clear, structured lessons in grammar, vocabulary, speaking, pronunciation and IELTS \u2014 study any time, at your own pace.',
                action: 'Browse the lessons',
                onTap: () => widget.goToTab(1),
              ),
              const SizedBox(height: 12),
              _PathCard(
                icon: Icons.school,
                title: 'Learn with the teacher',
                text: 'Live online classes and tuition with Jasmin \u2014 spoken English, grammar, linguistics & literature, and school to university tuition.',
                action: 'See classes & booking',
                onTap: () => widget.goToTab(2),
              ),
            ],
          ),
        ),
        const SizedBox(height: 26),
        // ---- latest lessons ----
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Eyebrow('Fresh from the academy'),
                      const SizedBox(height: 6),
                      Text('Latest lessons', style: t.titleLarge),
                    ],
                  ),
                  TextButton(
                    onPressed: () => widget.goToTab(1),
                    child: const Text('All lessons'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (_loading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (_latest.isEmpty)
                Text('Lessons are on their way \u2014 please check again soon.', style: t.bodySmall)
              else
                ..._latest.map((a) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: LessonCard(
                        article: a,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => LessonDetailScreen(article: a)),
                        ),
                      ),
                    )),
            ],
          ),
        ),
        const SizedBox(height: 14),
        // ---- practice strip ----
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: JLColors.navy,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Practise with other learners',
                style: TextStyle(
                  fontFamily: 'serif',
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Join the Learners\u2019 Chat inside this app and practise English every day \u2014 the teacher reads along and keeps it kind.',
                style: TextStyle(color: Color(0xFFD7E1EE), height: 1.45),
              ),
              const SizedBox(height: 12),
              GoldButton('Open the chat', icon: Icons.chat_bubble, onPressed: () => widget.goToTab(3)),
            ],
          ),
        ),
        const SizedBox(height: 22),
        // ---- contact strip ----
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Eyebrow('Book a class'),
              const SizedBox(height: 6),
              Text('Talk to the academy', style: t.titleLarge),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  FilledButton.icon(
                    onPressed: () => _open(JLConfig.phoneTel),
                    icon: const Icon(Icons.call, size: 18),
                    label: const Text(JLConfig.phoneDisplay),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _open(JLConfig.whatsappUrl),
                    icon: const Icon(Icons.chat, size: 18),
                    label: const Text('WhatsApp'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _open(JLConfig.instagramUrl),
                    icon: const Icon(Icons.camera_alt, size: 18),
                    label: const Text('Instagram'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
      ],
    );
  }
}

class _PathCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String text;
  final String action;
  final VoidCallback onTap;
  const _PathCard({
    required this.icon,
    required this.title,
    required this.text,
    required this.action,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: JLColors.navy,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: JLColors.goldLight),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: t.titleMedium),
                    const SizedBox(height: 4),
                    Text(text, style: t.bodyMedium),
                    const SizedBox(height: 8),
                    Text(
                      action,
                      style: const TextStyle(
                        color: JLColors.gold,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A lesson row used on Home and in the Lessons list.
class LessonCard extends StatelessWidget {
  final Article article;
  final String? categoryName;
  final VoidCallback onTap;
  const LessonCard({super.key, required this.article, required this.onTap, this.categoryName});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (categoryName != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: JLColors.navy,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        categoryName!,
                        style: const TextStyle(color: JLColors.goldLight, fontSize: 11, fontWeight: FontWeight.w700),
                      ),
                    ),
                  if (article.isSample)
                    Padding(
                      padding: const EdgeInsets.only(left: 6),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          border: Border.all(color: JLColors.gold),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'Sample lesson',
                          style: TextStyle(color: JLColors.gold, fontSize: 11, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  const Spacer(),
                  Text('${article.readingTime} min read', style: t.bodySmall),
                ],
              ),
              const SizedBox(height: 8),
              Text(article.title, style: t.titleMedium),
              if (article.excerpt.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(article.excerpt, style: t.bodyMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
