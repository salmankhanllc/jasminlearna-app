import 'dart:convert';
import '../services/launcher.dart';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../config.dart';
import '../services/api.dart';
import '../services/settings.dart';
import '../theme.dart';

/// Settings is a clean menu: each item opens its own small screen.
/// Nothing is dumped on one long page.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: JLGradients.navyHero,
            borderRadius: BorderRadius.circular(22),
            boxShadow: const [
              BoxShadow(color: Color(0x330B1F33), blurRadius: 18, offset: Offset(0, 9)),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 54,
                height: 54,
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
                    fontSize: 19,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'JasminLearna Academy',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Settings — tap any item to open it.',
                      style: TextStyle(color: Color(0xFFD9F2EF), fontSize: 12.5),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0x33FFFFFF),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'App version 1.0.4',
                        style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const _GroupLabel('Learning'),
        _GroupCard(
          children: [
            _MenuTile(
              icon: Icons.person,
              title: 'Your chat name',
              subtitle: 'The name other learners see in the chat',
              onTap: () => _push(context, const _NameScreen()),
            ),
            _MenuTile(
              icon: Icons.text_fields,
              title: 'Text size',
              subtitle: 'Make reading smaller or larger',
              onTap: () => _push(context, const _TextSizeScreen()),
              last: true,
            ),
          ],
        ),
        const SizedBox(height: 18),
        const _GroupLabel('App'),
        _GroupCard(
          children: [
            _MenuTile(
              icon: Icons.system_update,
              title: 'App updates',
              subtitle: 'Check for the newest version of the app',
              onTap: () => _push(context, const _UpdatesScreen()),
            ),
            _MenuTile(
              icon: Icons.lock,
              title: 'Your account',
              subtitle: 'Your sign-in and signing out',
              onTap: () => _push(context, const _AccountScreen()),
              last: true,
            ),
          ],
        ),
        const SizedBox(height: 18),
        const _GroupLabel('Support'),
        _GroupCard(
          children: [
            _MenuTile(
              icon: Icons.contact_phone,
              title: 'Contact the academy',
              subtitle: 'Website, Instagram, WhatsApp and phone',
              onTap: () => _push(context, const _ContactScreen()),
            ),
            _MenuTile(
              icon: Icons.info,
              title: 'About JasminLearna',
              subtitle: 'About this app',
              onTap: () => _push(context, const _AboutScreen()),
              last: true,
            ),
          ],
        ),
      ],
    );
  }

  void _push(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }
}

class _GroupLabel extends StatelessWidget {
  final String text;
  const _GroupLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        text.toUpperCase(),
        style: const TextStyle(
          color: JLColors.gold,
          fontWeight: FontWeight.w800,
          fontSize: 11.5,
          letterSpacing: 1.6,
        ),
      ),
    );
  }
}

class _GroupCard extends StatelessWidget {
  final List<Widget> children;
  const _GroupCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: premiumCard(radius: 18),
      child: Column(children: children),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool last;
  const _MenuTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.last = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE3F4F1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: JLColors.navy, size: 21),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(fontWeight: FontWeight.w700, color: JLColors.navy, fontSize: 15)),
                      const SizedBox(height: 1),
                      Text(subtitle, style: const TextStyle(color: JLColors.muted, fontSize: 12.5)),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: JLColors.muted),
              ],
            ),
          ),
        ),
        if (!last)
          const Padding(
            padding: EdgeInsets.only(left: 69, right: 14),
            child: Divider(height: 1, color: JLColors.line),
          ),
      ],
    );
  }
}

class _SubScaffold extends StatelessWidget {
  final String title;
  final Widget child;
  const _SubScaffold({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        flexibleSpace: const DecoratedBox(
          decoration: BoxDecoration(gradient: JLGradients.navyHero),
        ),
      ),
      body: ListView(padding: const EdgeInsets.fromLTRB(20, 20, 20, 28), children: [child]),
    );
  }
}

Future<void> openExternal(BuildContext context, String url) =>
    openExternalLink(context, url);

// ---------------- Your chat name ----------------
class _NameScreen extends StatefulWidget {
  const _NameScreen();

  @override
  State<_NameScreen> createState() => _NameScreenState();
}

class _NameScreenState extends State<_NameScreen> {
  final _name = TextEditingController();
  bool _busy = false;
  String? _note;
  bool _signedIn = api.session != null;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final n = await api.fetchMyChatName();
    if (mounted) {
      setState(() {
        _signedIn = api.session != null;
        if (n != null) _name.text = n;
      });
    }
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.length < 2) {
      setState(() => _note = 'Please enter a name of at least 2 characters.');
      return;
    }
    setState(() => _busy = true);
    final ok = await api.saveChatName(name);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _note = ok ? 'Saved \u2014 your new name is now used in the chat.' : 'That name could not be saved. Please try again.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return _SubScaffold(
      title: 'Your chat name',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('This is the name other learners see when you write in the Learners\u2019 Chat.', style: t.bodyMedium),
          const SizedBox(height: 16),
          if (!_signedIn)
            Text('Sign in on the Chat tab first \u2014 then your chat name can be changed here.', style: t.bodyMedium)
          else ...[
            TextField(
              controller: _name,
              maxLength: 40,
              decoration: const InputDecoration(labelText: 'Your name in the chat', counterText: ''),
            ),
            const SizedBox(height: 14),
            GoldButton('Save name', onPressed: _busy ? null : _save),
            if (_note != null) ...[
              const SizedBox(height: 12),
              Text(_note!, style: const TextStyle(color: Color(0xFF33691E))),
            ],
          ],
        ],
      ),
    );
  }
}

// ---------------- Text size ----------------
class _TextSizeScreen extends StatelessWidget {
  const _TextSizeScreen();

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return _SubScaffold(
      title: 'Text size',
      child: AnimatedBuilder(
        animation: appSettings,
        builder: (context, _) {
          final current = appSettings.textScale;
          Widget option(String label, double value, String sample) {
            final selected = (current - value).abs() < 0.01;
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                title: Text(label, style: const TextStyle(fontWeight: FontWeight.w700, color: JLColors.navy)),
                subtitle: Text(sample, style: TextStyle(fontSize: 15 * value)),
                trailing: selected ? const Icon(Icons.check_circle, color: JLColors.gold) : const Icon(Icons.circle_outlined, color: JLColors.muted),
                onTap: () => appSettings.setTextScale(value),
              ),
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Choose the reading size that suits you. It applies across the whole app, straight away.', style: t.bodyMedium),
              const SizedBox(height: 16),
              option('Small', 0.92, 'Learn English with confidence.'),
              option('Standard', 1.0, 'Learn English with confidence.'),
              option('Large', 1.14, 'Learn English with confidence.'),
            ],
          );
        },
      ),
    );
  }
}

// ---------------- App updates ----------------
class _UpdatesScreen extends StatefulWidget {
  const _UpdatesScreen();

  @override
  State<_UpdatesScreen> createState() => _UpdatesScreenState();
}

/// The version the app checks against, published on the website.
const _versionFeedUrl = 'https://yasminuom-bot.github.io/jasminlearna/app-version.json';
const _thisVersionCode = 5;

class _UpdatesScreenState extends State<_UpdatesScreen> {
  String _status = 'You are on version ${JLConfig.appVersion}.';
  String? _apkUrl;
  bool _busy = false;

  Future<void> _check() async {
    setState(() {
      _busy = true;
      _status = 'Checking for updates\u2026';
      _apkUrl = null;
    });
    try {
      final r = await http.get(Uri.parse(_versionFeedUrl)).timeout(const Duration(seconds: 15));
      if (r.statusCode == 200) {
        final j = jsonDecode(r.body) as Map<String, dynamic>;
        final code = (j['code'] ?? 1) as int;
        final version = (j['version'] ?? '') as String;
        if (code > _thisVersionCode) {
          setState(() {
            _status = 'A new version ($version) is available.';
            _apkUrl = (j['apk'] ?? '') as String;
          });
        } else {
          setState(() => _status = 'You have the latest version (${JLConfig.appVersion}).');
        }
      } else {
        setState(() => _status = 'The update check could not be completed. Please try again later.');
      }
    } catch (_) {
      setState(() => _status = 'The update check could not be completed. Check your connection and try again.');
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return _SubScaffold(
      title: 'App updates',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('When a new version of the JasminLearna app is released, you can update it from right here \u2014 no need to hunt for the file.', style: t.bodyMedium),
          const SizedBox(height: 16),
          Text(_status, style: t.bodyMedium),
          const SizedBox(height: 14),
          GoldButton('Check for updates', icon: Icons.refresh, onPressed: _busy ? null : _check),
          if (_apkUrl != null && _apkUrl!.isNotEmpty) ...[
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => openExternal(context, _apkUrl!),
              icon: const Icon(Icons.download, size: 18),
              label: const Text('Download the new version'),
            ),
            const SizedBox(height: 8),
            Text('The new version downloads, then your phone asks you to install it over this one. Your account and settings stay as they are.', style: t.bodySmall),
          ],
        ],
      ),
    );
  }
}

// ---------------- Your account ----------------
class _AccountScreen extends StatefulWidget {
  const _AccountScreen();

  @override
  State<_AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<_AccountScreen> {
  bool _busy = false;

  Future<void> _signOut() async {
    setState(() => _busy = true);
    await api.signOut();
    if (mounted) {
      setState(() => _busy = false);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Signed out.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final session = api.session;
    return _SubScaffold(
      title: 'Your account',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (session == null) ...[
            Text('You are not signed in.', style: t.titleMedium),
            const SizedBox(height: 8),
            Text('One free account is used for the Learners\u2019 Chat. Sign in \u2014 or create your account \u2014 on the Chat tab.', style: t.bodyMedium),
          ] else ...[
            Text('Signed in as', style: t.bodySmall),
            const SizedBox(height: 4),
            Text(session.email, style: t.titleMedium),
            const SizedBox(height: 16),
            Text('Sign out when you are finished on a shared phone. Your chat name and messages stay saved for when you return.', style: t.bodyMedium),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _busy ? null : _signOut,
              icon: const Icon(Icons.logout, size: 18),
              label: const Text('Sign out'),
            ),
          ],
        ],
      ),
    );
  }
}

// ---------------- Contact ----------------
class _ContactScreen extends StatelessWidget {
  const _ContactScreen();

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return _SubScaffold(
      title: 'Contact the academy',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Questions about classes, or ready to book? Reach JasminLearna directly \u2014 tap any item to open it.', style: t.bodyMedium),
          const SizedBox(height: 16),
          _MenuTile(
            icon: Icons.language,
            title: 'Our website',
            subtitle: 'yasminuom-bot.github.io/jasminlearna',
            onTap: () => openExternal(context, JLConfig.websiteUrl),
          ),
          _MenuTile(
            icon: Icons.camera_alt,
            title: 'Instagram',
            subtitle: '@itsjasminlearna \u2014 the teacher\u2019s page',
            onTap: () => openExternal(context, JLConfig.instagramUrl),
          ),
          _MenuTile(
            icon: Icons.chat,
            title: 'WhatsApp',
            subtitle: 'Message the academy to book a class',
            onTap: () => openExternal(context, JLConfig.whatsappUrl),
          ),
          _MenuTile(
            icon: Icons.call,
            title: 'Phone',
            subtitle: JLConfig.phoneDisplay,
            onTap: () => openExternal(context, JLConfig.phoneTel),
          ),
        ],
      ),
    );
  }
}

// ---------------- About ----------------
class _AboutScreen extends StatelessWidget {
  const _AboutScreen();

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return _SubScaffold(
      title: 'About JasminLearna',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('JasminLearna', style: t.titleLarge),
          const SizedBox(height: 6),
          Text('Learn English with Confidence \u2014 the online English academy of teacher Jasmin. Free lessons, live online classes and tuition, and a learners\u2019 chat to practise every day.', style: t.bodyMedium),
          const SizedBox(height: 14),
          Text('App version ${JLConfig.appVersion}', style: t.bodySmall),
        ],
      ),
    );
  }
}
