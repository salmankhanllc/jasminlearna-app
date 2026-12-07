import 'package:flutter/material.dart';

import '../services/api.dart';
import '../theme.dart';
import 'home.dart' show coverFor, coverIsNetwork;

/// One lesson, read inside the app. The stored lesson content is simple
/// HTML; it is converted to clean text blocks (headings, paragraphs,
/// lists) for native reading.
class LessonDetailScreen extends StatelessWidget {
  final Article article;
  const LessonDetailScreen({super.key, required this.article});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final blocks = htmlToBlocks(article.content);
    return Scaffold(
      appBar: AppBar(
        title: const Text('JasminLearna'),
        flexibleSpace: const DecoratedBox(
          decoration: BoxDecoration(gradient: JLGradients.navyHero),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: SizedBox(
              height: 180,
              width: double.infinity,
              child: coverIsNetwork(article)
                  ? Image.network(article.featuredImage, fit: BoxFit.cover)
                  : Image.asset(coverFor(article, 0), fit: BoxFit.cover),
            ),
          ),
          const SizedBox(height: 18),
          const Eyebrow('Lesson'),
          const SizedBox(height: 8),
          Text(article.title, style: t.headlineMedium),
          const SizedBox(height: 8),
          Text(
            'By ${article.authorName} \u00b7 ${article.readingTime} min read',
            style: t.bodySmall,
          ),
          const Divider(height: 28, color: JLColors.line),
          if (article.excerpt.isNotEmpty) ...[
            Text(
              article.excerpt,
              style: t.bodyMedium?.copyWith(fontStyle: FontStyle.italic, fontSize: 16),
            ),
            const SizedBox(height: 14),
          ],
          ...blocks.map((b) => _blockWidget(context, b)),
          const Divider(height: 36, color: JLColors.line),
          Text(
            'Want to study this with the teacher? Open the Classes tab to book a live online class.',
            style: t.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _blockWidget(BuildContext context, Block b) {
    final t = Theme.of(context).textTheme;
    switch (b.kind) {
      case BlockKind.h2:
        return Padding(
          padding: const EdgeInsets.only(top: 18, bottom: 6),
          child: Text(b.text, style: t.titleLarge),
        );
      case BlockKind.h3:
        return Padding(
          padding: const EdgeInsets.only(top: 14, bottom: 4),
          child: Text(b.text, style: t.titleMedium),
        );
      case BlockKind.bullet:
        return Padding(
          padding: const EdgeInsets.only(left: 6, bottom: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('\u2022  ', style: TextStyle(color: JLColors.gold, fontWeight: FontWeight.w900)),
              Expanded(child: Text(b.text, style: t.bodyMedium?.copyWith(fontSize: 15.5))),
            ],
          ),
        );
      case BlockKind.quote:
        return Container(
          margin: const EdgeInsets.symmetric(vertical: 10),
          padding: const EdgeInsets.all(14),
          decoration: const BoxDecoration(
            color: Color(0xFFF3EDDD),
            border: Border(left: BorderSide(color: JLColors.gold, width: 3)),
          ),
          child: Text(b.text, style: t.bodyMedium?.copyWith(fontStyle: FontStyle.italic)),
        );
      case BlockKind.paragraph:
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text(b.text, style: t.bodyMedium?.copyWith(fontSize: 15.5)),
        );
    }
  }
}

enum BlockKind { h2, h3, bullet, quote, paragraph }

class Block {
  final BlockKind kind;
  final String text;
  const Block(this.kind, this.text);
}

/// Minimal HTML-to-blocks conversion for the lesson editor's output
/// (paragraphs, h2/h3, lists, blockquotes, bold/italic stripped).
List<Block> htmlToBlocks(String html) {
  if (html.trim().isEmpty) return [];
  var s = html;
  s = s.replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n');
  s = s.replaceAll(RegExp(r'</p>', caseSensitive: false), '\u0001p\u0002');
  s = s.replaceAll(RegExp(r'</h2>', caseSensitive: false), '\u0001h2\u0002');
  s = s.replaceAll(RegExp(r'</h3>', caseSensitive: false), '\u0001h3\u0002');
  s = s.replaceAll(RegExp(r'</li>', caseSensitive: false), '\u0001li\u0002');
  s = s.replaceAll(RegExp(r'</blockquote>', caseSensitive: false), '\u0001q\u0002');
  s = s.replaceAll(RegExp(r'<[^>]+>'), '');
  s = _decodeEntities(s);
  // Each segment after a \u0001 begins with the closing kind of the text
  // that came BEFORE it: "Grammar" + \u0001 + "h2" + \u0002 + "Hello" ...
  final segments = s.split('\u0001');
  final blocks = <Block>[];
  var pending = segments.first.trim();
  for (var i = 1; i < segments.length; i++) {
    final seg = segments[i];
    final idx = seg.indexOf('\u0002');
    if (idx < 0) {
      pending = seg.trim();
      continue;
    }
    final kind = seg.substring(0, idx);
    final rest = seg.substring(idx + 1);
    if (pending.isNotEmpty) {
      switch (kind) {
        case 'h2':
          blocks.add(Block(BlockKind.h2, pending));
          break;
        case 'h3':
          blocks.add(Block(BlockKind.h3, pending));
          break;
        case 'li':
          blocks.add(Block(BlockKind.bullet, pending));
          break;
        case 'q':
          blocks.add(Block(BlockKind.quote, pending));
          break;
        default:
          blocks.add(Block(BlockKind.paragraph, pending));
      }
    }
    pending = rest.trim();
  }
  if (pending.isNotEmpty) blocks.add(Block(BlockKind.paragraph, pending));
  return blocks;
}

String _decodeEntities(String s) {
  return s
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&amp;', '&')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'")
      .replaceAll('&rsquo;', '\u2019')
      .replaceAll('&lsquo;', '\u2018')
      .replaceAll('&ldquo;', '\u201C')
      .replaceAll('&rdquo;', '\u201D')
      .replaceAll('&mdash;', '\u2014')
      .replaceAll('&ndash;', '\u2013')
      .replaceAll('&hellip;', '\u2026');
}
