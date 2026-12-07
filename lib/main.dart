import 'package:flutter/material.dart';

import 'screens/classes.dart';
import 'screens/chat.dart';
import 'screens/home.dart';
import 'screens/lessons.dart';
import 'screens/settings_screen.dart';
import 'services/api.dart';
import 'services/settings.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await appSettings.load();
  await api.loadSession();
  runApp(const JasminLearnaApp());
}

class JasminLearnaApp extends StatelessWidget {
  const JasminLearnaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: appSettings,
      builder: (context, child) {
        return MaterialApp(
          title: 'JasminLearna',
          debugShowCheckedModeBanner: false,
          theme: buildJLTheme(),
          builder: (context, inner) {
            final mq = MediaQuery.of(context);
            return MediaQuery(
              data: mq.copyWith(
                textScaler: TextScaler.linear(appSettings.textScale),
              ),
              child: inner ?? const SizedBox.shrink(),
            );
          },
          home: const AppShell(),
        );
      },
    );
  }
}

/// The app frame: brand bar on top, five sections below — Home, Lessons,
/// Classes, Chat and Settings, each its own page inside the one app.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _tab = 0;

  void _goToTab(int tab) => setState(() => _tab = tab);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: const DecoratedBox(
          decoration: BoxDecoration(gradient: JLGradients.navyHero),
        ),
        titleSpacing: 16,
        title: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                border: Border.all(color: JLColors.goldLight, width: 1.4),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'JL',
                style: TextStyle(
                  fontFamily: 'serif',
                  fontWeight: FontWeight.w700,
                  color: JLColors.goldLight,
                  fontSize: 15,
                ),
              ),
            ),
            const SizedBox(width: 10),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'JasminLearna',
                  style: TextStyle(fontFamily: 'serif', fontWeight: FontWeight.w700, fontSize: 18),
                ),
                Text(
                  'Learn English with Confidence',
                  style: TextStyle(fontSize: 10.5, color: Color(0xFFC7D3E3), letterSpacing: 0.6),
                ),
              ],
            ),
          ],
        ),
      ),
      body: IndexedStack(
        index: _tab,
        children: [
          HomeScreen(goToTab: _goToTab),
          const LessonsScreen(),
          const ClassesScreen(),
          const ChatScreen(),
          const SettingsScreen(),
        ],
      ),
      bottomNavigationBar: Container(
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          boxShadow: const [
            BoxShadow(color: Color(0x260B1F33), blurRadius: 20, offset: Offset(0, 8)),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: NavigationBar(
            selectedIndex: _tab,
            onDestinationSelected: _goToTab,
            destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.menu_book), label: 'Lessons'),
          NavigationDestination(icon: Icon(Icons.school), label: 'Classes'),
          NavigationDestination(icon: Icon(Icons.chat_bubble), label: 'Chat'),
              NavigationDestination(icon: Icon(Icons.settings), label: 'Settings'),
            ],
          ),
        ),
      ),
    );
  }
}
