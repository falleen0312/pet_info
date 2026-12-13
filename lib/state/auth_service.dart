import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_state.dart';

class AuthResult {
  const AuthResult.ok() : error = null;
  const AuthResult.fail(this.error);
  final String? error;
  bool get ok => error == null;
}

/// Local-only accounts (stored on this device, no server).
/// Passwords are stored as a hash, but this is NOT production security –
/// use a real backend (e.g. Firebase Auth) for a real release.
class AuthService extends ChangeNotifier {
  AuthService._();
  static final AuthService instance = AuthService._();

  static const _usersKey = 'petinfo_users_v1';
  static const _sessionKey = 'petinfo_session_v1';

  String? _currentEmail;
  bool get isLoggedIn => _currentEmail != null;

  String _hash(String email, String password) => sha256
      .convert(utf8.encode('petinfo:${email.toLowerCase()}:$password'))
      .toString();

  Map<String, dynamic> _readUsers(SharedPreferences prefs) {
    final raw = prefs.getString(_usersKey);
    if (raw == null) return {};
    return Map<String, dynamic>.from(jsonDecode(raw) as Map);
  }

  /// Call once before runApp(): restores the last signed-in user.
  Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final email = prefs.getString(_sessionKey);
      if (email == null) return;
      final user = _readUsers(prefs)[email] as Map?;
      if (user == null) return;
      await AppState.instance
          .loadForUser(email: email, name: user['name'] as String);
      _currentEmail = email;
    } catch (_) {
      // If anything is unreadable, the user simply sees the login screen.
    }
  }

  Future<AuthResult> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final key = email.trim().toLowerCase();
    try {
      final prefs = await SharedPreferences.getInstance();
      final users = _readUsers(prefs);
      if (users.containsKey(key)) {
        return const AuthResult.fail(
            'An account with this email already exists. Try logging in.');
      }
      users[key] = {'name': name.trim(), 'hash': _hash(key, password)};
      await prefs.setString(_usersKey, jsonEncode(users));
      await _signIn(prefs, key, name.trim());
      return const AuthResult.ok();
    } catch (_) {
      return const AuthResult.fail('Something went wrong. Please try again.');
    }
  }

  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    final key = email.trim().toLowerCase();
    try {
      final prefs = await SharedPreferences.getInstance();
      final user = _readUsers(prefs)[key] as Map?;
      if (user == null || user['hash'] != _hash(key, password)) {
        return const AuthResult.fail('Email or password is incorrect.');
      }
      await _signIn(prefs, key, user['name'] as String);
      return const AuthResult.ok();
    } catch (_) {
      return const AuthResult.fail('Something went wrong. Please try again.');
    }
  }

  Future<void> _signIn(SharedPreferences prefs, String key, String name) async {
    await AppState.instance.loadForUser(email: key, name: name);
    await prefs.setString(_sessionKey, key);
    _currentEmail = key;
    notifyListeners(); // AuthGate swaps Login -> app
  }

  Future<void> logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_sessionKey);
    } catch (_) {}
    AppState.instance.unload();
    _currentEmail = null;
    notifyListeners(); // AuthGate swaps app -> Login
  }
}
