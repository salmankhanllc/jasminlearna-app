import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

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
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: const Text(
                'JL',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: JLColors.navy,
                  fontSize: 14.5,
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
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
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
            destinations: [
              NavigationDestination(
                icon: _navIcon('home', false),
                selectedIcon: _navIcon('home', true),
                label: 'Home',
              ),
              NavigationDestination(
                icon: _navIcon('book', false),
                selectedIcon: _navIcon('book', true),
                label: 'Lessons',
              ),
              NavigationDestination(
                icon: _navIcon('classes', false),
                selectedIcon: _navIcon('classes', true),
                label: 'Classes',
              ),
              NavigationDestination(
                icon: _navIcon('chat', false),
                selectedIcon: _navIcon('chat', true),
                label: 'Chat',
              ),
              NavigationDestination(
                icon: _navIcon('settings', false),
                selectedIcon: _navIcon('settings', true),
                label: 'Settings',
              ),
            ],
          ),
        ),
      ),
    );
  }
}


/// Bottom-bar icon: the app's own line icons, tinted by state.
Widget _navIcon(String name, bool selected) {
  return SvgPicture.asset(
    'assets/icons/$name.svg',
    width: 24,
    height: 24,
    colorFilter: ColorFilter.mode(
      selected ? Colors.white : JLColors.muted,
      BlendMode.srcIn,
    ),
  );
}
