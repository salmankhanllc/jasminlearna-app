import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../config.dart';

/// A signed-in user's session, persisted on the device.
class Session {
  final String accessToken;
  final String refreshToken;
  final String userId;
  final String email;
  final int expiresAtMs;

  Session({
    required this.accessToken,
    required this.refreshToken,
    required this.userId,
    required this.email,
    required this.expiresAtMs,
  });

  bool get isExpired =>
      DateTime.now().millisecondsSinceEpoch > expiresAtMs - 30000;

  Map<String, dynamic> toJson() => {
        'access_token': accessToken,
        'refresh_token': refreshToken,
        'user_id': userId,
        'email': email,
        'expires_at': expiresAtMs,
      };

  static Session? fromJson(Map<String, dynamic> j) {
    if (j['access_token'] == null || j['user_id'] == null) return null;
    return Session(
      accessToken: j['access_token'] as String,
      refreshToken: (j['refresh_token'] ?? '') as String,
      userId: j['user_id'] as String,
      email: (j['email'] ?? '') as String,
      expiresAtMs: (j['expires_at'] ?? 0) as int,
    );
  }
}

class Category {
  final String id;
  final String name;
  final String slug;
  final String description;
  Category({required this.id, required this.name, required this.slug, required this.description});
  factory Category.fromJson(Map<String, dynamic> j) => Category(
        id: j['id'] as String,
        name: (j['name'] ?? '') as String,
        slug: (j['slug'] ?? '') as String,
        description: (j['description'] ?? '') as String,
      );
}

class Article {
  final String id;
  final String title;
  final String slug;
  final String excerpt;
  final String content;
  final String featuredImage;
  final String? categoryId;
  final String authorName;
  final bool isSample;
  final int readingTime;
  final DateTime? publishedAt;

  Article({
    required this.id,
    required this.title,
    required this.slug,
    required this.excerpt,
    required this.content,
    required this.featuredImage,
    required this.categoryId,
    required this.authorName,
    required this.isSample,
    required this.readingTime,
    required this.publishedAt,
  });

  factory Article.fromJson(Map<String, dynamic> j) => Article(
        id: j['id'] as String,
        title: (j['title'] ?? '') as String,
        slug: (j['slug'] ?? '') as String,
        excerpt: (j['excerpt'] ?? '') as String,
        content: (j['content'] ?? '') as String,
        featuredImage: (j['featured_image'] ?? '') as String,
        categoryId: j['category_id'] as String?,
        authorName: (j['author_name'] ?? 'Jasmin') as String,
        isSample: (j['is_sample'] ?? false) as bool,
        readingTime: (j['reading_time'] ?? 5) as int,
        publishedAt:
            j['published_at'] != null ? DateTime.tryParse(j['published_at'] as String) : null,
      );
}

class ChatMessage {
  final String id;
  final String userId;
  final String displayName;
  final String body;
  final DateTime createdAt;
  ChatMessage({
    required this.id,
    required this.userId,
    required this.displayName,
    required this.body,
    required this.createdAt,
  });
  factory ChatMessage.fromJson(Map<String, dynamic> j) => ChatMessage(
        id: j['id'].toString(),
        userId: (j['user_id'] ?? '') as String,
        displayName: (j['display_name'] ?? 'Learner') as String,
        body: (j['body'] ?? '') as String,
        createdAt: DateTime.tryParse((j['created_at'] ?? '') as String) ?? DateTime.now(),
      );
}

/// Thin Supabase REST client (Auth + PostgREST), matching the website's
/// backend exactly — same project, same tables, same RLS rules.
class Api {
  static const _prefsKey = 'jl_session_v1';
  Session? session;

  Uri _rest(String path) => Uri.parse('${JLConfig.supabaseUrl}/rest/v1/$path');
  Uri _auth(String path) => Uri.parse('${JLConfig.supabaseUrl}/auth/v1/$path');

  Map<String, String> _headers({bool useSession = true}) {
    final token = (useSession && session != null) ? session!.accessToken : JLConfig.anonKey;
    return {
      'apikey': JLConfig.anonKey,
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };
  }

  // ---------- session persistence ----------
  Future<void> loadSession() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsKey);
    if (raw != null) {
      session = Session.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      if (session != null && session!.isExpired) {
        await refreshSession();
      }
    }
  }

  Future<void> _saveSession(Session s) async {
    session = s;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, jsonEncode(s.toJson()));
  }

  Future<void> clearSession() async {
    session = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_prefsKey);
  }

  Session _sessionFromAuthResponse(Map<String, dynamic> j) {
    final user = (j['user'] ?? {}) as Map<String, dynamic>;
    final expiresIn = (j['expires_in'] ?? 3600) as int;
    return Session(
      accessToken: j['access_token'] as String,
      refreshToken: (j['refresh_token'] ?? '') as String,
      userId: (user['id'] ?? '') as String,
      email: (user['email'] ?? '') as String,
      expiresAtMs: DateTime.now().millisecondsSinceEpoch + expiresIn * 1000,
    );
  }

  String _authError(http.Response r) {
    try {
      final j = jsonDecode(r.body) as Map<String, dynamic>;
      return (j['msg'] ?? j['message'] ?? j['error_description'] ?? 'Something went wrong.')
          .toString();
    } catch (_) {
      return 'Something went wrong (${r.statusCode}).';
    }
  }

  /// Returns null on success, or an error message.
  Future<String?> signIn(String email, String password) async {
    final r = await http.post(
      _auth('token?grant_type=password'),
      headers: _headers(useSession: false),
      body: jsonEncode({'email': email, 'password': password}),
    );
    if (r.statusCode == 200) {
      await _saveSession(_sessionFromAuthResponse(jsonDecode(r.body) as Map<String, dynamic>));
      return null;
    }
    return _authError(r);
  }

  /// Returns 'confirm' when email confirmation is required, null when a
  /// session was created immediately, or an error message.
  Future<String?> signUp(String email, String password) async {
    final r = await http.post(
      _auth('signup'),
      headers: _headers(useSession: false),
      body: jsonEncode({
        'email': email,
        'password': password,
        'email_redirect_to':
            'https://yasminuom-bot.github.io/jasminlearna/chat.html',
      }),
    );
    if (r.statusCode == 200 || r.statusCode == 201) {
      final j = jsonDecode(r.body) as Map<String, dynamic>;
      if (j['access_token'] != null) {
        await _saveSession(_sessionFromAuthResponse(j));
        return null;
      }
      return 'confirm';
    }
    return _authError(r);
  }

  Future<bool> refreshSession() async {
    if (session == null || session!.refreshToken.isEmpty) return false;
    final r = await http.post(
      _auth('token?grant_type=refresh_token'),
      headers: _headers(useSession: false),
      body: jsonEncode({'refresh_token': session!.refreshToken}),
    );
    if (r.statusCode == 200) {
      await _saveSession(_sessionFromAuthResponse(jsonDecode(r.body) as Map<String, dynamic>));
      return true;
    }
    await clearSession();
    return false;
  }

  Future<void> signOut() async {
    if (session != null) {
      try {
        await http.post(_auth('logout'), headers: _headers());
      } catch (_) {}
    }
    await clearSession();
  }

  Future<void> ensureFresh() async {
    if (session != null && session!.isExpired) await refreshSession();
  }

  // ---------- content ----------
  Future<List<Category>> fetchCategories() async {
    final r = await http.get(
      _rest('categories?select=*&order=sort_order.asc'),
      headers: _headers(useSession: false),
    );
    if (r.statusCode != 200) return [];
    final list = jsonDecode(r.body) as List<dynamic>;
    return list.map((e) => Category.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<Article>> fetchArticles() async {
    final r = await http.get(
      _rest('articles?select=*&status=eq.published&order=published_at.desc&limit=100'),
      headers: _headers(useSession: false),
    );
    if (r.statusCode != 200) return [];
    final list = jsonDecode(r.body) as List<dynamic>;
    return list.map((e) => Article.fromJson(e as Map<String, dynamic>)).toList();
  }

  // ---------- chat ----------
  Future<String?> fetchMyChatName() async {
    if (session == null) return null;
    await ensureFresh();
    final r = await http.get(
      _rest('chat_users?select=display_name&user_id=eq.${session!.userId}'),
      headers: _headers(),
    );
    if (r.statusCode != 200) return null;
    final list = jsonDecode(r.body) as List<dynamic>;
    if (list.isEmpty) return null;
    return (list.first as Map<String, dynamic>)['display_name'] as String?;
  }

  Future<bool> saveChatName(String name) async {
    if (session == null) return false;
    await ensureFresh();
    final r = await http.post(
      _rest('chat_users'),
      headers: {..._headers(), 'Prefer': 'resolution=merge-duplicates'},
      body: jsonEncode({'user_id': session!.userId, 'display_name': name}),
    );
    return r.statusCode == 200 || r.statusCode == 201;
  }

  Future<bool> fetchMyIsAdmin() async {
    if (session == null) return false;
    await ensureFresh();
    final r = await http.get(
      _rest('profiles?select=role&id=eq.${session!.userId}'),
      headers: _headers(),
    );
    if (r.statusCode != 200) return false;
    final list = jsonDecode(r.body) as List<dynamic>;
    if (list.isEmpty) return false;
    return (list.first as Map<String, dynamic>)['role'] == 'admin';
  }

  /// Profiles of chat participants, used to badge the teacher (admin).
  Future<Set<String>> fetchAdminIds() async {
    final r = await http.get(
      _rest('profiles?select=id&role=eq.admin'),
      headers: _headers(),
    );
    if (r.statusCode != 200) return {};
    final list = jsonDecode(r.body) as List<dynamic>;
    return list.map((e) => (e as Map<String, dynamic>)['id'] as String).toSet();
  }

  Future<List<ChatMessage>> fetchMessages({int limit = 50}) async {
    await ensureFresh();
    final r = await http.get(
      _rest('chat_messages?select=id,user_id,display_name,body,created_at&order=created_at.desc&limit=$limit'),
      headers: _headers(),
    );
    if (r.statusCode != 200) return [];
    final list = jsonDecode(r.body) as List<dynamic>;
    return list
        .map((e) => ChatMessage.fromJson(e as Map<String, dynamic>))
        .toList()
        .reversed
        .toList();
  }

  Future<ChatMessage?> sendMessage(String name, String body) async {
    if (session == null) return null;
    await ensureFresh();
    final r = await http.post(
      _rest('chat_messages'),
      headers: {..._headers(), 'Prefer': 'return=representation'},
      body: jsonEncode({
        'user_id': session!.userId,
        'display_name': name,
        'body': body,
      }),
    );
    if (r.statusCode == 201) {
      final list = jsonDecode(r.body) as List<dynamic>;
      if (list.isNotEmpty) return ChatMessage.fromJson(list.first as Map<String, dynamic>);
    }
    return null;
  }

  Future<bool> deleteMessage(String id) async {
    await ensureFresh();
    final r = await http.delete(
      _rest('chat_messages?id=eq.$id'),
      headers: _headers(),
    );
    return r.statusCode == 200 || r.statusCode == 204;
  }
}

/// The single shared API instance.
final api = Api();
