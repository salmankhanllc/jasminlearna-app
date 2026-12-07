import 'package:flutter/material.dart';

import '../config.dart';
import '../services/api.dart';
import '../services/launcher.dart';
import '../theme.dart';
import '../widgets/anim.dart';
import 'lesson_detail.dart';

/// Fallback photos for lesson covers, rotated by position — real academy
/// photography bundled with the app.
const _coverPhotos = [
  'assets/img/hero-online-lesson.jpg',
  'assets/img/students-learning.jpg',
  'assets/img/online-tutoring.jpg',
  'assets/img/english-classroom.jpg',
];

String coverFor(Article a, int index) =>
    a.featuredImage.isNotEmpty ? a.featuredImage : _coverPhotos[index % _coverPhotos.length];

bool coverIsNetwork(Article a) => a.featuredImage.isNotEmpty;

/// Academy home — a modern dashboard: animated photo hero, live counters,
/// quick actions, the two study paths and the latest lessons.
class HomeScreen extends StatefulWidget {
  final void Function(int tab) goToTab;
  const HomeScreen({super.key, required this.goToTab});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  List<Article> _latest = [];
  int _lessonCount = 0;
  int _categoryCount = 0;
  bool _loading = true;
  late final AnimationController _sheen = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 5),
  )..repeat();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _sheen.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final all = await api.fetchArticles();
      final cats = await api.fetchCategories();
      if (mounted) {
        setState(() {
          _latest = all.take(3).toList();
          _lessonCount = all.length;
          _categoryCount = cats.length;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _open(String url) => openExternalLink(context, url);

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        // ---- animated photo hero ----
        FadeInSlide(
          child: Container(
            margin: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            height: 300,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(26),
              boxShadow: const [
                BoxShadow(color: Color(0x330B1F33), blurRadius: 24, offset: Offset(0, 12)),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(26),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset('assets/img/hero-online-lesson.jpg', fit: BoxFit.cover),
                  const DecoratedBox(decoration: BoxDecoration(gradient: JLGradients.photoShade)),
                  // slow light sweep across the hero
                  AnimatedBuilder(
                    animation: _sheen,
                    builder: (context, _) {
                      return Positioned(
                        left: -120 + (_sheen.value * 520),
                        top: -40,
                        bottom: -40,
                        child: Transform.rotate(
                          angle: 0.35,
                          child: Container(
                            width: 90,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.white.withValues(alpha: 0),
                                  Colors.white.withValues(alpha: 0.10),
                                  Colors.white.withValues(alpha: 0),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: JLColors.gold,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'ONLINE ENGLISH ACADEMY',
                            style: TextStyle(
                              color: JLColors.navyDark,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.4,
                            ),
                          ),
                        ),
                        const Spacer(),
                        const Text(
                          'Learn English\nwith Confidence',
                          style: TextStyle(
                            fontFamily: 'serif',
                            fontSize: 31,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            height: 1.1,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Free lessons, live online classes and a learners\u2019 chat \u2014 taught by Jasmin.',
                          style: TextStyle(color: Color(0xFFD7E1EE), height: 1.4, fontSize: 13.5),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            GoldButton('Start learning', onPressed: () => widget.goToTab(1)),
                            const SizedBox(width: 10),
                            Pressable(
                              onTap: () => widget.goToTab(2),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
                                decoration: BoxDecoration(
                                  border: Border.all(color: Colors.white70),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Text(
                                  'See classes',
                                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),
        // ---- live counters ----
        FadeInSlide(
          delay: const Duration(milliseconds: 120),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
              decoration: premiumCard(),
              child: Row(
                children: [
                  _Stat(value: _lessonCount, label: 'Free lessons', icon: Icons.menu_book),
                  const _StatDivider(),
                  _Stat(value: _categoryCount, label: 'Topics', icon: Icons.grid_view_rounded),
                  const _StatDivider(),
                  const _Stat(value: 4, label: 'Live classes', icon: Icons.school),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        // ---- quick actions ----
        FadeInSlide(
          delay: const Duration(milliseconds: 200),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Eyebrow('Quick actions'),
                const SizedBox(height: 6),
                Text('What would you like to do?', style: t.titleLarge),
                const SizedBox(height: 14),
                Row(
                  children: [
                    _QuickAction(
                      icon: Icons.chat_bubble,
                      label: 'WhatsApp',
                      sub: 'Book a class',
                      onTap: () => _open(JLConfig.whatsappUrl),
                    ),
                    const SizedBox(width: 12),
                    _QuickAction(
                      icon: Icons.call,
                      label: 'Call us',
                      sub: JLConfig.phoneDisplay,
                      onTap: () => _open(JLConfig.phoneTel),
                    ),
                    const SizedBox(width: 12),
                    _QuickAction(
                      icon: Icons.camera_alt,
                      label: 'Instagram',
                      sub: '@itsjasminlearna',
                      onTap: () => _open(JLConfig.instagramUrl),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 26),
        // ---- two paths ----
        FadeInSlide(
          delay: const Duration(milliseconds: 280),
          child: Padding(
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
              const SizedBox(height: 6),
              if (_loading)
                const Column(
                  children: [
                    ShimmerBox(height: 190),
                    SizedBox(height: 12),
                    ShimmerBox(height: 190),
                  ],
                )
              else if (_latest.isEmpty)
                Text('Lessons are on their way \u2014 please check again soon.', style: t.bodySmall)
              else
                ..._latest.asMap().entries.map((e) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: FadeInSlide(
                        delay: Duration(milliseconds: 120 * e.key),
                        child: LessonCard(
                          article: e.value,
                          index: e.key,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => LessonDetailScreen(article: e.value)),
                          ),
                        ),
                      ),
                    )),
            ],
          ),
        ),
        const SizedBox(height: 10),
        // ---- chat CTA ----
        FadeInSlide(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: JLGradients.navyHero,
              borderRadius: BorderRadius.circular(22),
              boxShadow: const [
                BoxShadow(color: Color(0x330B1F33), blurRadius: 20, offset: Offset(0, 10)),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.forum, color: JLColors.goldLight, size: 22),
                    SizedBox(width: 8),
                    Text(
                      'Learners\u2019 Chat',
                      style: TextStyle(
                        fontFamily: 'serif',
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Practise English every day with other learners \u2014 the teacher reads along and keeps it kind.',
                  style: TextStyle(color: Color(0xFFD7E1EE), height: 1.45),
                ),
                const SizedBox(height: 14),
                GoldButton('Open the chat', icon: Icons.chat_bubble, onPressed: () => widget.goToTab(3)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 30),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  final int value;
  final String label;
  final IconData icon;
  const _Stat({required this.value, required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: JLColors.gold, size: 20),
          const SizedBox(height: 6),
          AnimatedCounter(
            value: value,
            style: const TextStyle(
              fontFamily: 'serif',
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: JLColors.navy,
            ),
          ),
          Text(label, style: const TextStyle(color: JLColors.muted, fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _StatDivider extends StatelessWidget {
  const _StatDivider();

  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 52, color: JLColors.line);
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final String sub;
  final VoidCallback onTap;
  const _QuickAction({required this.icon, required this.label, required this.sub, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Pressable(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          decoration: premiumCard(radius: 18),
          child: Column(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: const BoxDecoration(
                  gradient: JLGradients.navyHero,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: JLColors.goldLight, size: 20),
              ),
              const SizedBox(height: 8),
              Text(label, style: const TextStyle(fontWeight: FontWeight.w800, color: JLColors.navy, fontSize: 13)),
              Text(
                sub,
                style: const TextStyle(color: JLColors.muted, fontSize: 10.5),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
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
    return Pressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: premiumCard(),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: JLGradients.navyHero,
                borderRadius: BorderRadius.circular(14),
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
                  Row(
                    children: [
                      Text(
                        action,
                        style: const TextStyle(color: JLColors.gold, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.arrow_forward, size: 15, color: JLColors.gold),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A lesson card with a photo cover — used on Home and in the Lessons list.
class LessonCard extends StatelessWidget {
  final Article article;
  final String? categoryName;
  final int index;
  final VoidCallback onTap;
  const LessonCard({
    super.key,
    required this.article,
    required this.onTap,
    this.categoryName,
    this.index = 0,
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cover = coverFor(article, index);
    return Pressable(
      onTap: onTap,
      child: Container(
        decoration: premiumCard(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              child: SizedBox(
                height: 130,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (coverIsNetwork(article))
                      Image.network(cover, fit: BoxFit.cover)
                    else
                      Image.asset(cover, fit: BoxFit.cover),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0x00000000), Color(0x59000000)],
                        ),
                      ),
                    ),
                    Positioned(
                      left: 12,
                      bottom: 10,
                      child: Row(
                        children: [
                          if (categoryName != null)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                              decoration: BoxDecoration(
                                color: JLColors.gold,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                categoryName!,
                                style: const TextStyle(
                                  color: JLColors.navyDark,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          if (article.isSample)
                            Container(
                              margin: const EdgeInsets.only(left: 6),
                              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text(
                                'Sample lesson',
                                style: TextStyle(
                                  color: JLColors.navy,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Positioned(
                      right: 12,
                      bottom: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xB3000000),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${article.readingTime} min read',
                          style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(article.title, style: t.titleMedium),
                  if (article.excerpt.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(article.excerpt, style: t.bodyMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
