import 'dart:async';

import 'package:flutter/material.dart';

import '../services/api.dart';
import '../theme.dart';

/// The Learners' Chat — one room for all learners, inside the app.
/// Sign in / create account, choose a chat name, then chat. The teacher
/// (admin) is badged and can remove any message; learners can remove
/// their own.
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

enum _Stage { loading, signedOut, needsName, room }

class _ChatScreenState extends State<ChatScreen> {
  _Stage _stage = _Stage.loading;
  String? _myName;
  bool _iAmAdmin = false;
  Set<String> _adminIds = {};
  List<ChatMessage> _messages = [];
  Timer? _timer;
  final _scroll = ScrollController();
  final _input = TextEditingController();
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _scroll.dispose();
    _input.dispose();
    super.dispose();
  }

  Future<void> _bootstrap() async {
    if (api.session == null) {
      if (mounted) setState(() => _stage = _Stage.signedOut);
      return;
    }
    final name = await api.fetchMyChatName();
    if (!mounted) return;
    if (name == null || name.trim().isEmpty) {
      setState(() => _stage = _Stage.needsName);
    } else {
      _myName = name;
      _iAmAdmin = await api.fetchMyIsAdmin();
      if (mounted) {
        setState(() => _stage = _Stage.room);
        _startRoom();
      }
    }
  }

  Future<void> _startRoom() async {
    await _refreshMessages(initial: true);
    _adminIds = await api.fetchAdminIds();
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) => _refreshMessages());
  }

  Future<void> _refreshMessages({bool initial = false}) async {
    if (_stage != _Stage.room) return;
    final msgs = await api.fetchMessages();
    if (!mounted || _stage != _Stage.room) return;
    final grew = msgs.length != _messages.length;
    setState(() => _messages = msgs);
    if (initial || grew) _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _send() async {
    final text = _input.text.trim();
    if (text.isEmpty || _myName == null || _sending) return;
    setState(() => _sending = true);
    final sent = await api.sendMessage(_myName!, text);
    if (!mounted) return;
    setState(() => _sending = false);
    if (sent != null) {
      _input.clear();
      setState(() => _messages = [..._messages, sent]);
      _scrollToBottom();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Your message could not be sent. Please try again.')),
      );
    }
  }

  Future<void> _delete(ChatMessage m) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete this message?'),
        content: const Text('It will be removed from the chat for everyone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Keep')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
        ],
      ),
    );
    if (ok == true) {
      final done = await api.deleteMessage(m.id);
      if (done && mounted) {
        setState(() => _messages = _messages.where((x) => x.id != m.id).toList());
      }
    }
  }

  Future<void> _signOut() async {
    _timer?.cancel();
    await api.signOut();
    if (mounted) {
      setState(() {
        _stage = _Stage.signedOut;
        _messages = [];
        _myName = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    switch (_stage) {
      case _Stage.loading:
        return const Center(child: CircularProgressIndicator());
      case _Stage.signedOut:
        return _AuthView(onSignedIn: _bootstrap);
      case _Stage.needsName:
        return _NameView(
          onSaved: (name) {
            _myName = name;
            setState(() => _stage = _Stage.room);
            _startRoom();
          },
          onSignOut: _signOut,
        );
      case _Stage.room:
        return _roomView(context);
    }
  }

  Widget _roomView(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final myId = api.session?.userId;
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
          color: Colors.white,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Learners\u2019 Chat', style: t.titleMedium),
                    Text(
                      'Chatting as ${_myName ?? ''}${_iAmAdmin ? ' (Teacher)' : ''}',
                      style: t.bodySmall,
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => _refreshMessages(),
                icon: const Icon(Icons.refresh),
                tooltip: 'Refresh',
              ),
              IconButton(
                onPressed: _signOut,
                icon: const Icon(Icons.logout),
                tooltip: 'Sign out',
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: JLColors.line),
        Expanded(
          child: _messages.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      'No messages yet. Say hello \u2014 in English!',
                      style: t.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : ListView.builder(
                  controller: _scroll,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  itemCount: _messages.length,
                  itemBuilder: (context, i) {
                    final m = _messages[i];
                    final mine = m.userId == myId;
                    final teacher = _adminIds.contains(m.userId);
                    final canDelete = mine || _iAmAdmin;
                    return Align(
                      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
                      child: GestureDetector(
                        onLongPress: canDelete ? () => _delete(m) : null,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.of(context).size.width * 0.78,
                          ),
                          decoration: BoxDecoration(
                            color: mine ? JLColors.navy : Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: mine ? null : Border.all(color: JLColors.line),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    m.displayName,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: mine ? JLColors.goldLight : JLColors.navy,
                                    ),
                                  ),
                                  if (teacher) ...[
                                    const SizedBox(width: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                                      decoration: BoxDecoration(
                                        color: JLColors.gold,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Text(
                                        'Teacher',
                                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: JLColors.navyDark),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(
                                m.body,
                                style: TextStyle(color: mine ? Colors.white : JLColors.ink, height: 1.4),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                _timeLabel(m.createdAt),
                                style: TextStyle(
                                  fontSize: 10.5,
                                  color: mine ? const Color(0xFFB9C7D8) : JLColors.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: TextField(
                  controller: _input,
                  maxLength: 500,
                  minLines: 1,
                  maxLines: 3,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _send(),
                  decoration: const InputDecoration(
                    hintText: 'Write a message in English\u2026',
                    counterText: '',
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: _sending ? null : _send,
                style: FilledButton.styleFrom(
                  backgroundColor: JLColors.gold,
                  foregroundColor: JLColors.navyDark,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                ),
                child: const Text('Send', style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _timeLabel(DateTime dt) {
    final local = dt.toLocal();
    final h = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final m = local.minute.toString().padLeft(2, '0');
    final ap = local.hour >= 12 ? 'PM' : 'AM';
    return '${local.day}/${local.month} $h:$m $ap';
  }
}

class _AuthView extends StatefulWidget {
  final Future<void> Function() onSignedIn;
  const _AuthView({required this.onSignedIn});

  @override
  State<_AuthView> createState() => _AuthViewState();
}

class _AuthViewState extends State<_AuthView> {
  bool _create = false;
  bool _busy = false;
  String? _note;
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final email = _email.text.trim();
    final pass = _password.text;
    if (email.isEmpty || pass.isEmpty) {
      setState(() => _note = 'Please enter your email and password.');
      return;
    }
    setState(() {
      _busy = true;
      _note = null;
    });
    String? result;
    try {
      result = _create ? await api.signUp(email, pass) : await api.signIn(email, pass);
    } catch (_) {
      result = 'Could not reach the academy. Check your connection and try again.';
    }
    if (!mounted) return;
    setState(() => _busy = false);
    if (result == null) {
      await widget.onSignedIn();
    } else if (result == 'confirm') {
      setState(() => _note =
          'Your account was created. Please tap the confirmation link in your email, then sign in here.');
      _create = false;
    } else {
      setState(() => _note = result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
      children: [
        const Eyebrow('Community'),
        const SizedBox(height: 6),
        Text('Learners\u2019 Chat', style: t.headlineMedium),
        const SizedBox(height: 8),
        Text(
          'Practise English with other learners. Sign in \u2014 or create a free account \u2014 to join the conversation.',
          style: t.bodyMedium,
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: ChoiceChip(
                label: const Text('Sign in'),
                selected: !_create,
                onSelected: (_) => setState(() => _create = false),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ChoiceChip(
                label: const Text('Create account'),
                selected: _create,
                onSelected: (_) => setState(() => _create = true),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'Email'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _password,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'Password'),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _busy ? null : _submit,
                  child: Text(_busy ? 'Please wait\u2026' : (_create ? 'Create my account' : 'Sign in to chat')),
                ),
                if (_note != null) ...[
                  const SizedBox(height: 12),
                  Text(_note!, style: const TextStyle(color: Color(0xFF8A6D1F))),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Please be kind and respectful, and write in English. The teacher reads the chat and may remove messages that are rude or off-topic.',
          style: t.bodySmall,
        ),
      ],
    );
  }
}

class _NameView extends StatefulWidget {
  final void Function(String name) onSaved;
  final VoidCallback onSignOut;
  const _NameView({required this.onSaved, required this.onSignOut});

  @override
  State<_NameView> createState() => _NameViewState();
}

class _NameViewState extends State<_NameView> {
  final _name = TextEditingController();
  bool _busy = false;
  String? _note;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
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
    setState(() => _busy = false);
    if (ok) {
      widget.onSaved(name);
    } else {
      setState(() => _note = 'That name could not be saved. Please try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
      children: [
        const Eyebrow('One more step'),
        const SizedBox(height: 6),
        Text('Choose your chat name', style: t.headlineMedium),
        const SizedBox(height: 8),
        Text('You are signed in. Tell the other learners what to call you.', style: t.bodyMedium),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _name,
                  maxLength: 40,
                  decoration: const InputDecoration(labelText: 'Your name in the chat', counterText: ''),
                ),
                const SizedBox(height: 14),
                GoldButton('Save and start chatting', onPressed: _busy ? null : _save),
                if (_note != null) ...[
                  const SizedBox(height: 12),
                  Text(_note!, style: const TextStyle(color: Color(0xFF8A6D1F))),
                ],
              ],
            ),
          ),
        ),
        TextButton(onPressed: widget.onSignOut, child: const Text('Sign out')),
      ],
    );
  }
}
