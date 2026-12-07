import 'package:flutter/material.dart';
import '../services/launcher.dart';

import '../config.dart';
import '../theme.dart';
import '../widgets/anim.dart';

class _Course {
  final String photo;
  final String chip;
  final String title;
  final String sub;
  final String desc;
  final List<String> learn;
  final List<String> skills;
  const _Course(this.photo, this.chip, this.title, this.sub, this.desc, this.learn, this.skills);
}

const _courses = <_Course>[
  _Course(
    'assets/img/students-learning.jpg',
    'SE',
    'Spoken English',
    'Conversation classes that build fluency, pronunciation and confidence.',
    'Spoken classes are built around actually speaking. Students practise real conversation, learn natural phrases for everyday and formal situations, and receive correction on pronunciation and fluency as they go.',
    [
      'Everyday conversation patterns',
      'Introducing yourself and making small talk',
      'Asking questions and giving clear answers',
      'Pronunciation, word stress and clear speech',
      'Speaking in formal situations',
      'Discussion \u2014 expressing opinions and ideas',
    ],
    ['Fluency', 'Pronunciation', 'Confidence', 'Listening'],
  ),
  _Course(
    'assets/img/english-classroom.jpg',
    'GR',
    'Grammar Classes',
    'The rules of English, explained clearly and practised properly.',
    'Grammar classes take the rules step by step \u2014 from the basic sentence to the tenses and structures that exams and real writing demand \u2014 with exercises and correction in every class.',
    [
      'Parts of speech and sentence building',
      'All the main tenses, in depth',
      'Articles, prepositions and common traps',
      'Conditionals and reported speech',
      'Sentence correction and editing',
      'Grammar for exams and formal writing',
    ],
    ['Accuracy', 'Writing', 'Exam readiness'],
  ),
  _Course(
    'assets/img/hero-online-lesson.jpg',
    'LL',
    'Linguistics & Literature',
    'For students of English language and literature at college and university.',
    'These classes support degree-level study: how language works (phonetics, morphology, syntax, semantics) and how to read and write about literature with confidence.',
    [
      'Phonetics and phonology',
      'Morphology and word formation',
      'Syntax and semantics',
      'Reading poetry, drama and fiction',
      'Literary terms and critical writing',
      'Exam and assignment preparation',
    ],
    ['Analysis', 'Academic writing', 'Degree support'],
  ),
  _Course(
    'assets/img/online-tutoring.jpg',
    'TU',
    'Tuition \u2014 School, College & University',
    'Personal tuition matched to the student\u2019s own syllabus.',
    'Tuition follows the student\u2019s own course \u2014 school, college or university \u2014 with lessons planned around their syllabus, their exams and the topics they find difficult.',
    [
      'Help with the student\u2019s own syllabus',
      'Exam preparation and revision plans',
      'Essay and assignment guidance',
      'Reading and comprehension practice',
      'Regular progress feedback',
    ],
    ['Syllabus support', 'Exam results', 'Study habits'],
  ),
];

/// The academy's classes, presented as course blocks, with booking.
class ClassesScreen extends StatelessWidget {
  const ClassesScreen({super.key});

  Future<void> _open(BuildContext context, String url) =>
      openExternalLink(context, url);

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
      children: [
        const Eyebrow('Our classes'),
        const SizedBox(height: 6),
        Text('Online Classes & Tuition', style: t.headlineMedium),
        const SizedBox(height: 8),
        Text(
          'All classes are held online and taught live by Jasmin herself, with clear explanations, regular practice and honest feedback. To book a class, call or message the academy \u2014 the buttons are under every class.',
          style: t.bodyMedium,
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: const [
            Chip(avatar: Icon(Icons.wifi, size: 16), label: Text('All online')),
            Chip(avatar: Icon(Icons.person, size: 16), label: Text('Live with the teacher')),
            Chip(avatar: Icon(Icons.layers, size: 16), label: Text('Beginner to Advanced')),
          ],
        ),
        const SizedBox(height: 18),
        ..._courses.asMap().entries.map((e) => Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: FadeInSlide(
                delay: Duration(milliseconds: 110 * e.key),
                child: _CourseCard(course: e.value, onBook: _open),
              ),
            )),
        const SizedBox(height: 4),
        Text(
          'Not sure which class fits you? Message the academy and Jasmin will guide you.',
          style: t.bodySmall,
        ),
      ],
    );
  }
}

class _CourseCard extends StatelessWidget {
  final _Course course;
  final void Function(BuildContext, String) onBook;
  const _CourseCard({required this.course, required this.onBook});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Container(
      decoration: premiumCard(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            child: SizedBox(
              height: 120,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(course.photo, fit: BoxFit.cover),
                  const DecoratedBox(decoration: BoxDecoration(gradient: JLGradients.photoShade)),
                  Positioned(
                    left: 16,
                    bottom: 10,
                    child: Text(
                      course.title,
                      style: const TextStyle(
                        fontFamily: 'serif',
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: JLColors.gold,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    course.chip,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: JLColors.navyDark,
                      fontSize: 16,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(course.title, style: t.titleLarge),
                      const SizedBox(height: 2),
                      Text(course.sub, style: t.bodySmall),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(course.desc, style: t.bodyMedium),
            const SizedBox(height: 14),
            Text('What you\u2019ll learn', style: t.titleMedium),
            const SizedBox(height: 6),
            ...course.learn.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.check_circle, size: 17, color: JLColors.gold),
                    const SizedBox(width: 8),
                    Expanded(child: Text(item, style: t.bodyMedium)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text('Skills you\u2019ll gain', style: t.titleMedium),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: course.skills
                  .map((s) => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3EDDD),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(s, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: JLColors.navy)),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: GoldButton('Book on WhatsApp', icon: Icons.chat, onPressed: () => onBook(context, JLConfig.whatsappUrl)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => onBook(context, JLConfig.phoneTel),
                    icon: const Icon(Icons.call, size: 18),
                    label: const Text('Call to book'),
                  ),
                ),
              ],
            ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
